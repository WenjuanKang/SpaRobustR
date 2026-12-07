# Windows PowerShell 5.1 / PowerShell 7. No Python required.
# Read a remote ZIP64 archive using HTTP ranges, not a full download.
$ErrorActionPreference = 'Stop'
$url = 'https://ftp.ebi.ac.uk/biostudies/fire/S-BIAD/146/S-BIAD2146/Files/STHELAR/sdata_slides/sdata_lung_s1.zarr.zip'
$length = [long]6785244249
$outDir = Join-Path ([Environment]::GetFolderPath('Desktop')) 'SpaRobustR_Day6'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.IO.Compression
if (-not ('Day6RangeStream' -as [type])) {
Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Net;
using System.Collections.Generic;
using System.Globalization;
public sealed class Day6RangeStream : Stream {
    readonly string url;
    readonly long length;
    readonly long budget;
    readonly int blockSize = 1024 * 1024;
    readonly Dictionary<long,byte[]> cache = new Dictionary<long,byte[]>();
    readonly Queue<long> order = new Queue<long>();
    long position;
    long fetched;
    string etag;
    public Day6RangeStream(string url, long length, long budget) {
        this.url=url; this.length=length; this.budget=budget;
    }
    public long Fetched { get { return fetched; } }
    public override bool CanRead { get { return true; } }
    public override bool CanSeek { get { return true; } }
    public override bool CanWrite { get { return false; } }
    public override long Length { get { return length; } }
    public override long Position { get { return position; } set { if(value<0) throw new IOException("Negative position"); position=value; } }
    byte[] Block(long start) {
        byte[] bytes;
        if(cache.TryGetValue(start,out bytes)) return bytes;
        long end=Math.Min(length-1,start+blockSize-1);
        int size=checked((int)(end-start+1));
        if(fetched+size>budget) throw new IOException("Download safety cap reached (160 MiB). No full archive downloaded.");
        HttpWebRequest req=(HttpWebRequest)WebRequest.Create(url);
        req.Method="GET"; req.Timeout=60000; req.ReadWriteTimeout=60000;
        req.AutomaticDecompression=DecompressionMethods.None;
        req.AddRange(start,end);
        if(!String.IsNullOrEmpty(etag)) req.Headers[HttpRequestHeader.IfMatch]=etag;
        using(HttpWebResponse resp=(HttpWebResponse)req.GetResponse()) {
            if(resp.StatusCode!=HttpStatusCode.PartialContent) throw new IOException("Expected HTTP 206, got "+resp.StatusCode);
            string expected=String.Format(CultureInfo.InvariantCulture,"bytes {0}-{1}/{2}",start,end,length);
            if(!String.Equals(resp.Headers["Content-Range"],expected,StringComparison.OrdinalIgnoreCase)) throw new IOException("Unexpected Content-Range: "+resp.Headers["Content-Range"]);
            if(resp.ContentLength!=size) throw new IOException("Unexpected range length");
            string tag=resp.Headers["ETag"];
            if(etag==null) etag=tag;
            else if(!String.Equals(etag,tag,StringComparison.Ordinal)) throw new IOException("Remote file changed during extraction");
            bytes=new byte[size];
            using(Stream s=resp.GetResponseStream()) {
                int n=0; while(n<size) { int r=s.Read(bytes,n,size-n); if(r==0) throw new EndOfStreamException(); n+=r; }
            }
        }
        fetched+=size;
        if(cache.Count>=8) cache.Remove(order.Dequeue());
        cache.Add(start,bytes); order.Enqueue(start);
        return bytes;
    }
    public override int Read(byte[] buffer,int offset,int count) {
        if(buffer==null) throw new ArgumentNullException("buffer");
        if(offset<0 || count<0 || offset>buffer.Length-count) throw new ArgumentOutOfRangeException();
        if(position>=length || count==0) return 0;
        int total=0;
        while(count>0 && position<length) {
            long start=(position/blockSize)*blockSize;
            byte[] b=Block(start);
            int local=(int)(position-start);
            int n=Math.Min(count,b.Length-local);
            Buffer.BlockCopy(b,local,buffer,offset,n);
            position+=n; offset+=n; count-=n; total+=n;
        }
        return total;
    }
    public override long Seek(long offset,SeekOrigin origin) {
        long p=origin==SeekOrigin.Begin?offset:origin==SeekOrigin.Current?checked(position+offset):checked(length+offset);
        Position=p; return p;
    }
    public override void Flush() {}
    public override void SetLength(long value) { throw new NotSupportedException(); }
    public override void Write(byte[] buffer,int offset,int count) { throw new NotSupportedException(); }
}
'@
}
$stream = New-Object Day6RangeStream -ArgumentList $url,$length,([long](160MB))
$archive = $null
$dest = $null
$fs = $null
$tmp = Join-Path $outDir 'STHELAR_lung_s1_minimal.zip.partial'
$final = Join-Path $outDir 'STHELAR_lung_s1_minimal.zip'
$listing = Join-Path $outDir 'zip_directory.tsv'
try {
    Write-Host 'Reading remote ZIP directory (ZIP64 supported)...'
    $archive = New-Object System.IO.Compression.ZipArchive -ArgumentList $stream,([IO.Compression.ZipArchiveMode]::Read),$true
    $entries = @($archive.Entries)
    $entries | ForEach-Object { "{0}`t{1}`t{2}" -f $_.FullName,$_.Length,$_.CompressedLength } | Set-Content -Encoding UTF8 $listing
    Write-Host ('ZIP entries: {0}' -f $entries.Count)
    $spatial = @($entries | Where-Object { $_.Name -ne '' -and $_.FullName -match '(?:^|/)table_cells/obsm/spatial(?:/|$)' })
    $obs = @($entries | Where-Object { $_.Name -ne '' -and $_.FullName -match '(?:^|/)table_cells/obs/' })
    if($spatial.Count -eq 0 -or $obs.Count -eq 0) {
        Write-Warning 'Expected table_cells/obs or obsm/spatial not found. Upload zip_directory.tsv; no large data were downloaded.'
        $entries | Where-Object { $_.FullName -match '(?:^|/)(obsm|table_cells|cell_boundaries)(?:/|$)' } | Select-Object -First 30 -ExpandProperty FullName | ForEach-Object { Write-Host $_ }
        return
    }
    # Include table/group metadata but omit expression matrices, images and other arrays.
    $chosen = @($entries | Where-Object {
        $_.Name -ne '' -and ($_.FullName -match '(?:^|/)table_cells/(?:obs/|obsm/spatial(?:/|$))' -or
        $_.FullName -match '(?:^|/)table_cells/(?:obsm/)?(?:\.zattrs|\.zgroup|zarr\.json)$')
    })
    $comp = [long](($chosen | Measure-Object -Property CompressedLength -Sum).Sum)
    $raw = [long](($chosen | Measure-Object -Property Length -Sum).Sum)
    Write-Host ('Selected {0} entries; ZIP compressed {1:N2} MiB; uncompressed {2:N2} MiB' -f $chosen.Count,($comp/1MB),($raw/1MB))
    if($comp -gt 100MB -or $raw -gt 300MB) { throw 'Selected files exceed safety limits. Upload zip_directory.tsv instead.' }
    $fs=[IO.File]::Open($tmp,[IO.FileMode]::Create,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
    $dest=New-Object System.IO.Compression.ZipArchive -ArgumentList $fs,([IO.Compression.ZipArchiveMode]::Create),$true
    $i=0
    foreach($entry in $chosen) {
        if($entry.FullName -match '(^|/)\.\.(?:/|$)' -or $entry.FullName.StartsWith('/') -or $entry.FullName.Contains('\')) { throw 'Unsafe ZIP path' }
        $target=$dest.CreateEntry($entry.FullName,[IO.Compression.CompressionLevel]::Optimal)
        $sourceStream=$entry.Open()
        try { $targetStream=$target.Open(); try { $sourceStream.CopyTo($targetStream) } finally { $targetStream.Dispose() } } finally { $sourceStream.Dispose() }
        $i++
        if($i % 20 -eq 0 -or $i -eq $chosen.Count) { Write-Host ('Extracted {0}/{1}; HTTP data {2:N2} MiB' -f $i,$chosen.Count,($stream.Fetched/1MB)) }
    }
    $dest.Dispose(); $dest=$null; $fs.Dispose(); $fs=$null
    Move-Item -LiteralPath $tmp -Destination $final -Force
    Write-Host 'PASS: minimal ZIP extracted.'
    Write-Host ('HTTP data received: {0:N2} MiB' -f ($stream.Fetched/1MB))
    Write-Host $final
} finally {
    if($null -ne $dest) { $dest.Dispose() }
    if($null -ne $fs) { $fs.Dispose() }
    if($null -ne $archive) { $archive.Dispose() }
    $stream.Dispose()
    if(Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force }
}
