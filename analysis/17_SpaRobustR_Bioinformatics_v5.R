# SpaRobustR | Bioinformatics figure panels v5
# Run from project root. No core algorithm changes. Read only archived results.
# SR_FIGURES=A,B,E,F,G (default ALL). All sizes below are in mm at final figure scale.
# Requires ggplot2 >= 3.4, scales. Optional ggrastr for dense cell points.
# F uses exact paired CSV previously created by v4; no arrow needed.
options(stringsAsFactors=FALSE)
args <- commandArgs(TRUE); if(length(args)) setwd(args[1])
stopifnot(requireNamespace('ggplot2',quietly=TRUE),requireNamespace('scales',quietly=TRUE))
if(packageVersion('ggplot2')<'3.4.0') stop('ggplot2 >= 3.4.0 required')
suppressPackageStartupMessages(library(ggplot2))
OUT <- 'publication_Bioinformatics_v5'; dir.create(OUT,showWarnings=FALSE)
SRC <- file.path(OUT,'source_data'); dir.create(SRC,showWarnings=FALSE)
V4 <- 'publication_Bioinformatics_v4/source_data'
FONT <- 'sans'; DPI <- 600; NAVY <- INK <- '#222222'; TEAL <- '#007F86'; RED <- AMBER <- '#C92F46'; PURPLE <- '#7651AB'; GREY <- '#91A0AF'
RASTER <- requireNamespace('ggrastr',quietly=TRUE) && capabilities('cairo')
read <- function(f){if(!file.exists(f))stop('Missing: ',f);read.csv(f,check.names=FALSE,stringsAsFactors=FALSE)}
source_csv <- function(d,n)write.csv(d,file.path(SRC,paste0(n,'.csv')),row.names=FALSE,na='')
pt <- function(...){if(RASTER)ggrastr::geom_point_rast(...,raster.dpi=DPI) else geom_point(...)}
base <- theme_classic(base_size=7.5,base_family=FONT)+theme(text=element_text(colour=INK),axis.text=element_text(colour=INK,size=7),axis.title=element_text(size=7.5),axis.line=element_line(linewidth=.3),axis.ticks=element_line(linewidth=.3),axis.ticks.length=grid::unit(1.5,'pt'),plot.title=element_text(size=8,face='bold'),plot.subtitle=element_text(size=6.7),legend.title=element_text(size=6.5),legend.text=element_text(size=6.5),legend.key=element_blank(),legend.position='bottom',plot.margin=margin(2,3,2,3),strip.background=element_blank(),strip.text=element_text(size=7,face='bold'))
theme_set(base)
manifest <- list(); errors<-character()
save <- function(p,n,w,h){
 dev<-if(capabilities('cairo'))grDevices::cairo_pdf else grDevices::pdf
 ggsave(file.path(OUT,paste0(n,'.pdf')),p,width=w,height=h,device=dev,units='mm',bg='white',limitsize=FALSE)
 ggsave(file.path(OUT,paste0(n,'.png')),p,width=w,height=h,units='mm',dpi=DPI,bg='white',limitsize=FALSE)
 manifest[[length(manifest)+1L]] <<- data.frame(file=paste0(n,'.pdf'),width_mm=w,height_mm=h)
 message('Saved: ',n)
}
want <- trimws(strsplit(Sys.getenv('SR_FIGURES','ALL'),',',fixed=TRUE)[[1]])
block <- function(k,fun){if(!('ALL'%in%want||k%in%want))return(invisible(NULL));tryCatch(fun(),error=function(e){errors<<-c(errors,paste(k,conditionMessage(e)));message('FAILED ',k,': ',conditionMessage(e))})}
short <- function(x){y<-gsub('_',' ',x,fixed=TRUE);dic<-c('Invasive Tumor'='Invasive','Prolif Invasive Tumor'='Prolif. inv.','Macrophages 1'='MAC1','Macrophages 2'='MAC2','T Cell & Tumor Hybrid'='T/tumor hybrid','Myoepi KRT15+'='ME KRT15+','Myoepi ACTA2+'='ME ACTA2+');i<-y%in%names(dic);y[i]<-unname(dic[y[i]]);y}
method_order<-c('targeted','rate_matched','uniform_support','uniform','reference')
method_lab<-setNames(c('SpaRobustR','Rate matched','Uniform support','Uniform','No change'),method_order)
method_pal<-setNames(c(TEAL,PURPLE,'#587E9F','#91A0AF','#B4BEC7'),method_order)
map_theme<-theme_void(base_size=7.5,base_family=FONT)+theme(plot.title=element_text(size=7.5,face='bold'),strip.text=element_text(size=7,face='bold',margin=margin(1,1,1,1)),legend.position='bottom',legend.text=element_text(size=6.2),legend.title=element_text(size=6.5),legend.margin=margin(0,0,0,0),legend.box.margin=margin(0,0,0,0),legend.key.height=grid::unit(2,'mm'),legend.key.width=grid::unit(3,'mm'),plot.margin=margin(1,1,1,1),panel.spacing=grid::unit(1.5,'mm'))
scale_bar<-function(xr,yr,len=1000){sx<-xr[1]+.045*diff(xr);sy<-yr[1]+.055*diff(yr);list(annotate('segment',x=sx,xend=sx+len,y=sy,yend=sy,colour=INK,linewidth=.45),annotate('text',x=sx+len/2,y=sy+.04*diff(yr),label=if(len==1000)'1 mm' else '200 \u00b5m',size=2.15,colour=INK))}
get_perf<-function(){b<-subset(read('day7_results/summary_by_tile.csv'),radius==35 & delta==.25);p<-subset(read('day7_results/summary_pooled.csv'),radius==35 & delta==.25);stopifnot(nrow(b)==205,all(table(b$method)==41),!anyDuplicated(b[c('method','tile')]),nrow(p)==5,all(p$n_pairs==380),all(p$n_tiles==41),setequal(b$method,method_order));list(b=b,p=p)}
# A: schematic only. Explain schematic nature in final figure legend.
block('A',function(){
  toy <- data.frame(id=1:8,x=c(.30,.80,1.35,.45,1.15,1.70,.80,1.55),
                    y=c(1.5,1.85,1.55,.95,1.05,.95,.38,.35),
                    type=c('A','A','B','C','A','B','C','B'))
  ed <- data.frame(i=c(1,1,2,2,3,3,4,4,5,5,6,7),j=c(2,4,3,5,5,6,5,7,6,7,8,8))
  ed$x<-toy$x[ed$i];ed$y<-toy$y[ed$i];ed$xend<-toy$x[ed$j];ed$yend<-toy$y[ed$j]
  toy2<-toy;toy2$x<-toy2$x+2.55;toy2$type[4]<-'A'
  ed2<-ed;ed2$x<-ed2$x+2.55;ed2$xend<-ed2$xend+2.55
  coords<-rbind(ed,ed2); pts<-rbind(toy,toy2)
  heads<-data.frame(x=c(1,3.55,6.1,9.1),label=c('Fixed spatial graph','Label perturbation','Analytical propagation','Breakdown threshold'))
  p<-ggplot()+geom_segment(data=coords,aes(x=x,y=y,xend=xend,yend=yend),colour='#A8B1B9',linewidth=.38)+
    geom_point(data=pts,aes(x,y,fill=type),shape=21,colour='white',stroke=.35,size=3.4)+
    geom_point(data=toy2[4,],aes(x,y),shape=21,fill=NA,colour=AMBER,stroke=.7,size=5)+
    geom_text(data=heads,aes(x=x,y=2.3,label=label),fontface='bold',size=2.75,colour=NAVY)+
    annotate('segment',x=c(1.92,4.47,7.25),xend=c(2.55,5.0,7.90),y=1.10,yend=1.10,arrow=grid::arrow(length=grid::unit(1.8,'mm')),colour=GREY,linewidth=.45)+
    annotate('text',x=2.23,y=1.35,label='Q',size=3.2,colour=NAVY,fontface='bold')+
    annotate('text',x=1,y=.04,label='Reference labels',size=2.5,colour=NAVY)+
    annotate('text',x=3.55,y=.04,label='Same positions; C to A',size=2.5,colour=NAVY)+
    annotate('rect',xmin=5.02,xmax=7.18,ymin=.30,ymax=1.90,fill='#EAF4F4',colour=NA)+
    annotate('text',x=6.10,y=1.60,label='O == H^T*A*H',parse=TRUE,size=3.1,colour=NAVY)+
    annotate('text',x=6.10,y=1.15,label='bar(O) == Q^T*O*Q',parse=TRUE,size=3.1,colour=TEAL)+
    annotate('text',x=6.10,y=.69,label='bar(E) == Q^T*E*Q',parse=TRUE,size=3.1,colour=TEAL)+
    annotate('text',x=6.10,y=.04,label='Mean-count score',size=2.5,colour=NAVY)+
    annotate('segment',x=8.15,xend=10.18,y=.30,yend=.30,colour=NAVY,linewidth=.35)+
    annotate('segment',x=8.15,xend=8.15,y=.30,yend=1.88,colour=NAVY,linewidth=.35)+
    annotate('segment',x=8.15,xend=10.18,y=.85,yend=.85,linetype=2,colour=GREY,linewidth=.35)+
    # Qualitative curve and crossing only; no numeric scale or fabricated data.
    geom_line(data=data.frame(x=seq(8.15,10.18,length.out=100),y=.45+1.35*exp(-1.1*seq(0,2.03,length.out=100))),aes(x,y),colour=TEAL,linewidth=.8)+
    annotate('segment',x=8.15+log(1.35/.40)/1.1,xend=8.15+log(1.35/.40)/1.1,y=.30,yend=.85,colour=AMBER,linetype=3,linewidth=.4)+
    annotate('point',x=8.15+log(1.35/.40)/1.1,y=.85,colour=AMBER,size=2.4)+
    annotate('text',x=9.12,y=.04,label='Perturbation level',size=2.5,colour=NAVY)+
    annotate('text',x=10.12,y=.99,label='Cutoff',hjust=1,colour=GREY,size=2.4)+
    scale_fill_manual(values=c(A='#26B7C7',B='#9968CB',C='#F2A23A'))+
    coord_cartesian(xlim=c(0,10.3),ylim=c(-.12,2.55),expand=FALSE,clip='off')+
    labs(caption=NULL)+
    theme_void(base_family=FONT)+theme(legend.position='none',plot.caption=element_text(size=7,colour=NAVY,hjust=0),plot.margin=margin(4,5,4,5))
  save(p,'A_method_framework',176,30)
})

# B: all 10 events; explicit direction in row labels and color legend.
block('B',function(){
 f<-subset(read('day5_results/relative_frontiers.csv'),dataset=='Full_section' & retained_fraction==0)
 stopifnot(nrow(f)==416,all(abs(f$source_rate_cap-.2)<1e-9))
 f$first_source<-pmin(f$effect_failure_source,f$support_failure_source,na.rm=TRUE)
 f$first_global<-pmin(f$effect_failure_global,f$support_failure_global,na.rm=TRUE)
 d<-f[is.finite(f$first_source),];stopifnot(nrow(d)==10,all(is.finite(d$first_global)))
 d$failure<-ifelse(!is.na(d$support_failure_source)&(is.na(d$effect_failure_source)|d$support_failure_source<d$effect_failure_source),'Support','Effect')
 d$direction<-paste(short(d$source),short(d$target),sep=' \u2192 ')
 d$pair<-paste(short(d$type_a),short(d$type_b),sep=' / ')
 d$label<-paste(d$pair,d$direction,sep='\n');stopifnot(!anyDuplicated(d$label))
 d$label<-factor(d$label,levels=d$label[order(d$first_source,decreasing=TRUE)])
 d$highlight<-d$source=='Invasive_Tumor'&d$target=='DCIS_2'&d$type_a=='DCIS_2'&d$type_b=='Prolif_Invasive_Tumor'
 stopifnot(sum(d$highlight)==1,abs(d$first_global[d$highlight]-.0191)<.0001)
 source_csv(d,'B_all_failure_events')
 pal<-c('Invasive \u2192 DCIS 2'='#C92F46','DCIS 1 \u2192 DCIS 2'='#3478B8','MAC1 \u2192 MAC2'='#7651AB','DCIS 2 \u2192 Invasive'='#C68B1B');stopifnot(setequal(names(pal),unique(d$direction)))
 p<-ggplot(d,aes(100*first_source,label))+geom_segment(aes(x=0,xend=100*first_source,yend=label,colour=direction),alpha=.45,linewidth=.45)+geom_point(aes(colour=direction,shape=failure),size=1.9)+geom_point(data=subset(d,highlight),shape=21,fill=NA,colour=INK,stroke=.5,size=3.3)+geom_text(aes(label=sprintf('%.1f',100*first_source)),hjust=-.45,size=2.05,colour=INK)+scale_colour_manual(values=pal,guide='none')+scale_shape_manual(values=c(Effect=16,Support=17),guide='none')+scale_x_continuous(limits=c(0,21.7),breaks=seq(0,20,5),expand=expansion(mult=c(0,.005)))+labs(x='First failure (% of source cells)',y=NULL,subtitle='10 failures / 416 evaluated scenarios')+theme(axis.text.y=element_text(size=6.2,lineheight=.88),axis.ticks.y=element_blank(),axis.line.y=element_blank(),panel.grid.major.x=element_line(colour='#E5E7EA',linewidth=.2),plot.subtitle=element_text(size=6.6))
 # Direction is explicitly printed on each row; standalone legend is supplied below.
 save(p,'B_ranked_failure_events',82,56)
 # Standalone key for AI if desired, with all four directions explicitly mapped.
 key<-data.frame(direction=names(pal),x=c(1,2,1,2),y=c(2,2,1,1))
 kp<-ggplot(key,aes(x,y))+geom_point(aes(colour=direction),size=2)+geom_text(aes(label=direction),hjust=0,nudge_x=.06,size=2.1)+scale_colour_manual(values=pal,guide='none')+coord_cartesian(xlim=c(.9,3),ylim=c(.5,2.5),clip='off')+theme_void()+theme(plot.margin=margin(1,2,1,1))
 save(kp,'B_direction_colour_key',82,11)
})
# E: same selected breast ROI as v4; all cells retained, white background.
block('E',function(){
 d<-read('day2_data/xenium_r1_cells.csv');stopifnot(nrow(d)==167780,!anyDuplicated(d$cell_id),all(is.finite(d$x)),all(is.finite(d$y)),!anyNA(d$cell_type))
 focus<-c('DCIS_2','Invasive_Tumor','Prolif_Invasive_Tumor');stopifnot(all(focus%in%d$cell_type));d$group<-ifelse(d$cell_type%in%focus,d$cell_type,'Other');d$tile<-paste(floor(d$x/1000),floor(d$y/1000),sep='_')
 tab<-table(d$tile,d$group);win<-names(which.max(apply(tab[,focus,drop=FALSE],1,min)));ij<-as.numeric(strsplit(win,'_',fixed=TRUE)[[1]]);r<-data.frame(xmin=ij[1]*1000,xmax=(ij[1]+1)*1000,ymin=ij[2]*1000,ymax=(ij[2]+1)*1000)
 prior<-file.path(V4,'E_ROI_bounds.csv');if(file.exists(prior))stopifnot(isTRUE(all.equal(unname(as.matrix(r)),unname(as.matrix(read(prior)[names(r)])))))
 source_csv(cbind(r,tile=win),'E_ROI_bounds')
 pal<-c(DCIS_2='#008F9C',Invasive_Tumor='#E9A029',Prolif_Invasive_Tumor='#A62DA0',Other='#BCC3C9');lab<-c('DCIS 2','Invasive','Prolif. invasive','Other')
 map<-function(z,roi=FALSE){xr<-if(roi)c(r$xmin,r$xmax)else range(d$x);yr<-if(roi)c(r$ymin,r$ymax)else range(d$y)
 p<-ggplot(z,aes(x,y))+pt(data=subset(z,group=='Other'),colour=pal['Other'],size=if(roi).20 else .10,alpha=.85,stroke=0)+pt(data=subset(z,group%in%focus[1:2]),aes(colour=group),size=if(roi).32 else .16,alpha=.95,stroke=0)+pt(data=subset(z,group==focus[3]),aes(colour=group),size=if(roi).43 else .24,alpha=1,stroke=0)+scale_colour_manual(values=pal,guide='none')+scale_bar(xr,yr,if(roi)200 else 1000)+coord_equal(xlim=xr,ylim=yr,expand=FALSE)+map_theme+theme(legend.position='none')
 if(!roi)p<-p+geom_rect(data=r,aes(xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax),inherit.aes=FALSE,colour=INK,fill=NA,linetype=2,linewidth=.4);p}
 save(map(d),'E_breast_white_full',56,47);save(map(subset(d,tile==win),TRUE),'E_breast_white_ROI',32,35)
 key<-data.frame(group=factor(names(pal),levels=names(pal)),x=c(1,2,3,4),y=1,label=lab)
 kp<-ggplot(key,aes(x,y))+geom_point(aes(colour=group),size=1.8)+geom_text(aes(label=label),hjust=0,nudge_x=.08,size=2.05)+scale_colour_manual(values=pal,guide='none')+coord_cartesian(xlim=c(.9,5),ylim=c(.8,1.2),clip='off')+theme_void()+theme(plot.margin=margin(1,2,1,1));save(kp,'E_breast_shared_legend',90,7)
 # Reuse exact continuous analytical curve and verify against archived Day 5 results.
 dirs<-c('publication_CNS_v3/source_data','publication_CNS_v2/source_data','publication_key_figures/source_data')
 dirs<-dirs[file.exists(file.path(dirs,'E_continuous_curves.csv'))];if(!length(dirs))stop('Missing exact curve cache. Run v3 E module to generate E_continuous_curves.csv first.')
 cu<-read(file.path(dirs[1],'E_continuous_curves.csv'));f<-subset(read('day5_results/relative_frontiers.csv'),dataset=='Full_section' & retained_fraction==0 & source=='Invasive_Tumor' & target=='DCIS_2' & type_a=='DCIS_2' & type_b=='Prolif_Invasive_Tumor')
 arch<-subset(read('day5_results/scenario_comparisons.csv'),dataset=='Full_section' & source=='Invasive_Tumor' & target=='DCIS_2' & type_a=='DCIS_2' & type_b=='Prolif_Invasive_Tumor')
 w<-mean(d$cell_type=='Invasive_Tumor');stopifnot(nrow(f)==1,nrow(arch)==3,all(is.finite(cu$directional)),all(is.finite(cu$uniform)),max(abs(cu$global_rate-cu$source_rate*w))<1e-8)
 j<-vapply(arch$source_rate,function(t)which.min(abs(cu$source_rate-t)),integer(1));i<-which.min(abs(cu$source_rate-f$effect_failure_source));stopifnot(max(abs(cu$source_rate[j]-arch$source_rate))<1e-8,max(abs(cu$directional[j]-arch$targeted_score))<1e-7,max(abs(cu$uniform[j]-arch$uniform_score))<1e-7,abs(cu$source_rate[i]-f$effect_failure_source)<1e-8,abs(cu$directional[i]+.25)<1e-7)
 source_csv(cu,'E_continuous_curves');source_csv(f,'E_exact_frontier')
 ll<-rbind(data.frame(x=100*cu$global_rate,y=cu$directional,model='Directional'),data.frame(x=100*cu$global_rate,y=cu$uniform,model='Uniform'));ll$model<-factor(ll$model,levels=c('Directional','Uniform'));th<-100*f$effect_failure_global
 p<-ggplot(ll,aes(x,y,colour=model))+annotate('rect',xmin=-Inf,xmax=Inf,ymin=-.25,ymax=.25,fill='#E9EDF0')+geom_hline(yintercept=0,colour=GREY,linewidth=.25)+geom_hline(yintercept=-.25,linetype=2,colour=INK,linewidth=.3)+geom_vline(xintercept=th,linetype=3,colour=RED,linewidth=.4)+geom_line(linewidth=.8)+annotate('point',x=th,y=-.25,shape=21,fill=RED,colour='white',size=2.5)+annotate('label',x=th+.15,y=-.9,label=sprintf('%.2f%% global\n%.2f%% of source',th,100*f$effect_failure_source),hjust=0,colour=RED,fill='white',label.size=0,size=2.5,fontface='bold')+scale_colour_manual(values=c(Directional=RED,Uniform=TEAL),labels=c('Invasive \u2192 DCIS 2','Uniform (matched rate)'))+scale_x_continuous(breaks=0:4,sec.axis=sec_axis(~./w,name='Source change (directional, %)',breaks=c(0,5,10,15,20)))+labs(x='Expected global label change (%)',y='DCIS 2 / prolif. invasive\nMean-count log2 enrichment',colour=NULL)+theme(legend.position='bottom',legend.direction='vertical',legend.key.height=grid::unit(2,'mm'),legend.spacing.y=grid::unit(0,'mm'),legend.margin=margin(0,0,0,0))
 save(p,'E_exact_breakdown_curve',82,52)
})
# F: use the exact matched 160,448 cells exported by v4. No new model fitting.
block('F',function(){
 z<-read(Sys.getenv('SR_PAIRED_CSV',file.path(V4,'F_exact_paired_cells.csv')))
 stopifnot(all(c('cell_id','x','y','ref','alt')%in%names(z)),nrow(z)==160448,!anyDuplicated(z$cell_id),!anyNA(z[c('cell_id','ref','alt')]),all(is.finite(z$x)),all(is.finite(z$y)))
 z$disagree<-z$ref!=z$alt;stopifnot(sum(z$disagree)==64538)
 # Confirm expected paired-cell categories and exact disagreement total.
 lev<-c('Epithelial','T_NK','Myeloid','Fibroblast_Myofibroblast','Blood_vessel','B_Plasma','Other','Specialized');stopifnot(all(c(z$ref,z$alt)%in%lev))
 ct<-read('day6_results/annotation_cross_tab.csv'); actual<-as.data.frame(table(reference=factor(z$ref,levels=lev),alternative=factor(z$alt,levels=lev)),stringsAsFactors=FALSE); chk<-merge(ct,actual,by=c('reference','alternative'),suffixes=c('_arch','_new'));stopifnot(nrow(chk)==64,all(chk$Freq_arch==chk$Freq_new))
 pal<-setNames(c('#E3A13A','#6F51A8','#CE543E','#248F75','#358EB5','#3A5FAE','#A7A9AD','#CC77B6'),lev);labs0<-setNames(c('Epithelial','T/NK','Myeloid','Fibro/myofibro','Vascular','B/plasma','Other','Specialized'),lev)
 # Same fixed 1 mm grid and 41 test-region IDs as Day 7; all paired cells in each tile.
 z$tile<-paste(floor(z$x/1000),floor(z$y/1000),sep='_');perf<-get_perf();b<-perf$b
 v<-merge(subset(b,method=='targeted',select=c(tile,n_pairs,MAE)),subset(b,method=='rate_matched',select=c(tile,MAE)),by='tile',suffixes=c('_spa','_rate'));stopifnot(nrow(v)==41)
 v$gain<-v$MAE_rate-v$MAE_spa;stopifnot(sum(v$gain>0)==36)
 n<-aggregate(as.integer(z$disagree),list(tile=z$tile),sum);names(n)[2]<-'n_disagree';t<-as.data.frame(table(z$tile),stringsAsFactors=FALSE);names(t)<-c('tile','n_paired');v<-merge(v,merge(t,n,by='tile'),by='tile');stopifnot(nrow(v)==41,all(v$n_paired>=500));v$disagreement<-v$n_disagree/v$n_paired
 xy<-do.call(rbind,strsplit(v$tile,'_',fixed=TRUE));v$xmin<-as.numeric(xy[,1])*1000;v$xmax<-v$xmin+1000;v$ymin<-as.numeric(xy[,2])*1000;v$ymax<-v$ymin+1000
 # Illustrative ROI: tested tile with the largest number of discordant paired cells; ties by tile ID.
 roi<-v[order(-v$n_disagree,v$tile),][1,];source_csv(v,'F_41_region_disagreement_and_gain');source_csv(roi,'F_selected_ROI');source_csv(subset(z,tile==roi$tile),'F_ROI_paired_cells')
 xr<-range(c(z$x,v$xmin,v$xmax));yr<-range(c(z$y,v$ymin,v$ymax))
 rr<-data.frame(xmin=roi$xmin,xmax=roi$xmax,ymin=roi$ymin,ymax=roi$ymax)
 paired<-function(z0,local=FALSE){a<-rbind(data.frame(x=z0$x,y=z0$y,label=z0$ref,annotation='Reference'),data.frame(x=z0$x,y=z0$y,label=z0$alt,annotation='SingleR'));a$annotation<-factor(a$annotation,levels=c('Reference','SingleR'));a$label<-factor(a$label,levels=lev)
 x0<-if(local)c(roi$xmin,roi$xmax)else xr;y0<-if(local)c(roi$ymin,roi$ymax)else yr
 p<-ggplot(a,aes(x,y,colour=label))+pt(size=if(local).25 else .105,stroke=0,alpha=.95)+facet_wrap(~annotation,nrow=1)+scale_colour_manual(values=pal,labels=labs0,drop=FALSE,guide='none')+coord_equal(xlim=x0,ylim=y0,expand=FALSE)+scale_bar(x0,y0,if(local)200 else 1000)+map_theme+theme(legend.position='none')
 if(!local)p<-p+geom_rect(data=rr,aes(xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax),inherit.aes=FALSE,colour=INK,fill=NA,linetype=2,linewidth=.4);p}
 save(paired(z),'F_paired_annotation_maps',90,23);save(paired(subset(z,tile==roi$tile),TRUE),'F_paired_annotation_ROI',90,24)
 # Shared categorical legend (8 types, 2 rows) as an independent editable panel.
 key<-data.frame(label=unname(labs0),type=names(labs0),x=rep(1:4,each=2),y=rep(2:1,4))
 kp<-ggplot(key,aes(x,y))+geom_point(aes(colour=type),size=1.8)+geom_text(aes(label=label),hjust=0,nudge_x=.08,size=1.95)+scale_colour_manual(values=pal,guide='none')+coord_cartesian(xlim=c(.9,5.15),ylim=c(.6,2.4),clip='off')+theme_void()+theme(plot.margin=margin(1,2,1,1));save(kp,'F_annotation_shared_legend',90,10)
 # Identical tile extents and plotting scale; blank tiles not assessed.
 tile_map<-function(value){p<-ggplot(z,aes(x,y))+pt(colour='#9CA5AD',size=.07,alpha=.6,stroke=0)+geom_rect(data=v,aes(xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,fill=.data[[value]]),inherit.aes=FALSE,colour='white',linewidth=.22,alpha=.73)+coord_equal(xlim=xr,ylim=yr,expand=FALSE)+scale_bar(xr,yr)+map_theme+theme(legend.position='right',legend.key.height=grid::unit(3.8,'mm'),legend.key.width=grid::unit(1.8,'mm'))
 if(value=='disagreement')p<-p+scale_fill_gradient(low='#F4E7E8',high=RED,limits=c(0,1),breaks=c(0,.5,1),labels=scales::label_percent(),name='Disagree')+geom_rect(data=rr,aes(xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax),inherit.aes=FALSE,colour=INK,fill=NA,linetype=2,linewidth=.35) else {lim<-max(abs(v$gain));p<-p+scale_fill_gradient2(low=RED,mid='#F1F2F2',high=TEAL,limits=c(-lim,lim),breaks=c(-.2,0,.2),name='MAE gain')};p}
 p1<-tile_map('disagreement');p2<-tile_map('gain');save(p1,'F_local_disagreement_grid',86,25);save(p2,'F_holdout_MAE_gain_grid',86,25)
 # Align plot-area and legend columns, so both maps have the same physical scale.
 g1<-ggplotGrob(p1);g2<-ggplotGrob(p2);stopifnot(length(g1$widths)==length(g2$widths));ww<-grid::unit.pmax(g1$widths,g2$widths);g1$widths<-ww;g2$widths<-ww
 g1$vp<-grid::viewport(x=.5,y=.75,width=1,height=25/52);g2$vp<-grid::viewport(x=.5,y=.25,width=1,height=25/52)
 save(grid::grobTree(g1,g2),'F_matched_grid_maps',86,52)
 # Cell-level disagreement supplementary view, not proof of local error rate.
 zz<-z[order(z$disagree),];p<-ggplot(zz,aes(x,y))+pt(data=subset(zz,!disagree),colour='#C4CBD0',size=.11,alpha=.75,stroke=0)+pt(data=subset(zz,disagree),colour=RED,size=.12,alpha=.85,stroke=0)+coord_equal(xlim=xr,ylim=yr,expand=FALSE)+scale_bar(xr,yr)+map_theme+labs(title='Annotation disagreement (40.22%)');save(p,'F_spatial_annotation_disagreement',115,50)
})
# G: horizontal raincloud, Tukey box, all 41 observed regional values per method.
block('G',function(){
 perf<-get_perf();b<-perf$b;p0<-perf$p;b$method<-factor(b$method,levels=method_order);b$y<-6-as.integer(b$method);stopifnot(all(is.finite(b$MAE)),all(b$MAE>=0));source_csv(b,'G_region_errors');source_csv(p0,'G_pooled_performance')
 # Density is descriptive; truncate visual density at zero, do not truncate data.
 xmax<-max(b$MAE)*1.03
 den<-do.call(rbind,lapply(method_order,function(k){q<-b[b$method==k,];dd<-density(q$MAE,from=0,to=xmax,n=256);yy<-q$y[1];data.frame(method=k,x=c(dd$x[1],dd$x,tail(dd$x,1)),y=c(yy,yy+.32*dd$y/max(dd$y),yy))}));den$method<-factor(den$method,levels=method_order)
 ss<-do.call(rbind,lapply(method_order,function(k){q<-b[b$method==k,];s<-boxplot.stats(q$MAE)$stats;data.frame(method=k,y=q$y[1],lo=s[1],q1=s[2],med=s[3],q3=s[4],hi=s[5])}));ss$method<-factor(ss$method,levels=method_order)
 set.seed(42);b$y_jitter<-b$y-.24+runif(nrow(b),-.095,.095)
 ma<-setNames(p0$MAE,p0$method);gain<-100*(1-ma['targeted']/ma['rate_matched']);stopifnot(abs(gain-20.17)<.02)
 p<-ggplot()+geom_polygon(data=den,aes(x,y,fill=method,group=method),alpha=.32,colour=NA)+geom_segment(data=ss,aes(x=lo,xend=hi,y=y-.045,yend=y-.045,colour=method),linewidth=.35)+geom_rect(data=ss,aes(xmin=q1,xmax=q3,ymin=y-.12,ymax=y+.03,colour=method),fill='white',linewidth=.4)+geom_segment(data=ss,aes(x=med,xend=med,y=y-.12,yend=y+.03,colour=method),linewidth=.55)+geom_point(data=b,aes(MAE,y_jitter,colour=method),size=.85,alpha=.70)+scale_colour_manual(values=method_pal,guide='none')+scale_fill_manual(values=method_pal,guide='none')+scale_y_continuous(breaks=5:1,labels=unname(method_lab),limits=c(.52,5.55),expand=c(0,0))+scale_x_continuous(limits=c(0,xmax),breaks=c(0,.5,1,1.5),expand=expansion(mult=c(.005,.01)))+labs(x='MAE per held-out region',y=NULL,subtitle=sprintf('Pooled MAE: %.3f vs %.3f (%.2f%% lower)',ma['targeted'],ma['rate_matched'],gain))+theme(axis.line.y=element_blank(),axis.ticks.y=element_blank(),axis.text.y=element_text(size=6.8),plot.subtitle=element_text(size=6.5),panel.grid.major.x=element_line(colour='#E5E7EA',linewidth=.2))
 save(p,'G_region_error_raincloud',86,52)
 # Full ECDF with independent zoom view; no omitted observations in full plot.
 a<-subset(read('day7_results/shared_label_associations.csv'),radius==35 & abs(score_reference)>=.25);stopifnot(nrow(a)==380)
 q<-do.call(rbind,lapply(method_order,function(k){col<-switch(k,targeted='score_targeted',rate_matched='score_rate_matched',uniform_support='score_uniform_support',uniform='score_uniform',reference='score_reference');data.frame(method=k,error=abs(a[[col]]-a$score_observed_alt))}));q$method<-factor(q$method,levels=method_order);stopifnot(nrow(q)==1900,all(is.finite(q$error)));source_csv(q,'G_association_absolute_errors')
 p<-ggplot(q,aes(error,colour=method))+stat_ecdf(geom='step',linewidth=.55,pad=TRUE)+scale_colour_manual(values=method_pal,labels=method_lab)+scale_y_continuous(labels=scales::label_percent(),breaks=seq(0,1,.25))+labs(x='Absolute prediction error',y='Cumulative associations',colour=NULL)+theme(legend.position='bottom',legend.text=element_text(size=6.5))+guides(colour=guide_legend(nrow=2));save(p,'G_prediction_error_ECDF_full',100,65);save(p+coord_cartesian(xlim=c(0,1.5))+labs(subtitle='Zoom: 0–1.5; ECDF computed from all 380 associations per method'),'G_prediction_error_ECDF_zoom',100,65)
})
if(length(manifest))source_csv(do.call(rbind,manifest),'export_manifest_mm')
writeLines(c('V5 | Archived data; no new fitting. A is schematic. B includes all 10 events, selected from 416 scenarios. E uses selected illustrative ROI. F: same 41 evaluated tiles, descriptive paired-cell disagreement and MAE gain; ROI selected by discordant cell count. G: 41 regions in one section, no independent-patient inference. Pooled MAE is association-weighted; box/density show equally weighted regions.', 'Errors:',errors,capture.output(sessionInfo())),file.path(OUT,'figure_run_log.txt'))
if(length(errors))stop('Some modules failed: ',paste(errors,collapse='; '))
message('Done: ',normalizePath(OUT))
