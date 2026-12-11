# SpaRobustR | Bioinformatics-inspired alternatives to v3 panels
# Run from project root. No modification to algorithm or previous results.
# SR_FIGURES=B,E,F,G (default ALL). Optional: SR_LUNG_META=/path/to/metadata.csv
# Requires ggplot2 >= 3.4, scales; arrow only if reading parquet.
options(stringsAsFactors=FALSE)
args <- commandArgs(TRUE); if(length(args)) setwd(args[1])
stopifnot(requireNamespace('ggplot2',quietly=TRUE),requireNamespace('scales',quietly=TRUE))
if(packageVersion('ggplot2')<'3.4.0') stop('ggplot2 >= 3.4.0 required')
suppressPackageStartupMessages(library(ggplot2))
OUT <- 'publication_Bioinformatics_v4'; dir.create(OUT,showWarnings=FALSE)
SRC <- file.path(OUT,'source_data'); dir.create(SRC,showWarnings=FALSE)
FONT <- 'sans'; TEAL <- '#007E87'; RED <- '#C83D31'; PURPLE <- '#7250A0'; INK <- '#232323'; GREY <- '#A9B0B7'
DPI <- 600; RASTER <- requireNamespace('ggrastr',quietly=TRUE) && capabilities('cairo')
read <- function(f){if(!file.exists(f))stop('Missing: ',f); read.csv(f,check.names=FALSE,stringsAsFactors=FALSE)}
source_csv <- function(d,n)write.csv(d,file.path(SRC,paste0(n,'.csv')),row.names=FALSE)
pt <- function(...){if(RASTER)ggrastr::geom_point_rast(...,raster.dpi=DPI) else geom_point(...)}
base <- theme_classic(base_size=8,base_family=FONT)+theme(text=element_text(colour=INK),axis.text=element_text(colour=INK,size=7.5),axis.title=element_text(size=8),axis.line=element_line(linewidth=.35),axis.ticks=element_line(linewidth=.3),axis.ticks.length=grid::unit(2,'pt'),plot.title=element_text(size=9,face='bold'),plot.subtitle=element_text(size=7.5),legend.title=element_text(size=7.5),legend.text=element_text(size=7.5),legend.key=element_blank(),legend.position='bottom',plot.margin=margin(4,5,4,4),strip.background=element_blank(),strip.text=element_text(size=8,face='bold'))
theme_set(base)
save <- function(p,n,w,h){dev<-if(capabilities('cairo'))grDevices::cairo_pdf else grDevices::pdf;ggsave(file.path(OUT,paste0(n,'.pdf')),p,width=w,height=h,device=dev,units='in',bg='white');ggsave(file.path(OUT,paste0(n,'.png')),p,width=w,height=h,units='in',dpi=DPI,bg='white');message('Saved: ',n)}
want <- trimws(strsplit(Sys.getenv('SR_FIGURES','ALL'),',',fixed=TRUE)[[1]]);errors<-character()
block <- function(k,fun){if(!('ALL'%in%want||k%in%want))return(invisible(NULL));tryCatch(fun(),error=function(e){errors<<-c(errors,paste(k,conditionMessage(e)));message('FAILED ',k,': ',conditionMessage(e))})}
short <- function(x){y<-gsub('_',' ',x,fixed=TRUE);dic<-c('Invasive Tumor'='Invasive','Prolif Invasive Tumor'='Prolif. inv.','Macrophages 1'='MAC1','Macrophages 2'='MAC2','T Cell & Tumor Hybrid'='T/tumor hybrid','Myoepi KRT15+'='ME KRT15+','Myoepi ACTA2+'='ME ACTA2+');i<-y%in%names(dic);y[i]<-unname(dic[y[i]]);y}
# B. Display all 10 first-failure events as a ranked dot plot rather than a sparse heatmap.
block('B',function(){
 f<-subset(read('day5_results/relative_frontiers.csv'),dataset=='Full_section' & retained_fraction==0)
 stopifnot(nrow(f)==416,all(abs(f$source_rate_cap-.2)<1e-9))
 f$first_source<-pmin(f$effect_failure_source,f$support_failure_source,na.rm=TRUE)
 f$first_global<-pmin(f$effect_failure_global,f$support_failure_global,na.rm=TRUE)
 d<-f[is.finite(f$first_source),];stopifnot(nrow(d)==10,all(is.finite(d$first_global)))
 d$failure<-ifelse(!is.na(d$support_failure_source)&(is.na(d$effect_failure_source)|d$support_failure_source<d$effect_failure_source),'Support','Effect')
 d$direction<-paste(short(d$source),short(d$target),sep=' \u2192 ')
 d$pair<-paste(short(d$type_a),short(d$type_b),sep=' / ')
 d$label<-paste(d$pair,d$direction,sep='\n')
 stopifnot(!anyDuplicated(d$label));d$label<-factor(d$label,levels=d$label[order(d$first_source,decreasing=TRUE)])
 source_csv(d,'B_all_failure_events');
 p<-ggplot(d,aes(100*first_source,label))+geom_segment(aes(x=0,xend=100*first_source,yend=label),colour='#D3D7DB',linewidth=.65)+geom_point(aes(colour=direction,shape=failure),size=2.8)+geom_text(aes(label=sprintf('%.1f',100*first_source)),hjust=-.35,size=2.5,colour=INK)+scale_colour_manual(values=setNames(c(RED,'#D58D24','#3C77AE',PURPLE),sort(unique(d$direction))))+scale_shape_manual(values=c(Effect=16,Support=17),drop=FALSE)+scale_x_continuous(limits=c(0,22),breaks=seq(0,20,5),expand=expansion(mult=c(0,.01)))+labs(x='First failure (% of source cells)',y=NULL,colour=NULL,shape=NULL)+theme(legend.position='none',axis.text.y=element_text(size=7.3),axis.ticks.y=element_blank(),axis.line.y=element_blank())
 save(p,'B_ranked_failure_events',4.9,3.5)
 # Retain full tested denominators in a separate compact companion plot.
 f$direction<-paste(short(f$source),short(f$target),sep=' \u2192 ');f$event<-as.integer(is.finite(f$first_source));tab<-aggregate(event~direction,f,function(x)c(failed=sum(x),tested=length(x)));t<-data.frame(direction=tab$direction,failed=tab$event[,1],tested=tab$event[,2]);t$rate<-t$failed/t$tested;t$direction<-factor(t$direction,levels=t$direction[order(t$rate,as.character(t$direction))]);source_csv(t,'B_scenario_denominators')
 p<-ggplot(t,aes(rate,direction))+geom_segment(aes(x=0,xend=rate,yend=direction),colour='#CED4D9',linewidth=.6)+geom_point(aes(colour=failed>0),size=2.2)+geom_text(aes(label=paste0(failed,'/',tested)),hjust=-.25,size=2.4)+scale_colour_manual(values=c('TRUE'=RED,'FALSE'=GREY),guide='none')+scale_x_continuous(labels=scales::label_percent(),limits=c(0,.2))+labs(x='Evaluated associations with failure',y=NULL)+theme(axis.ticks.y=element_blank(),axis.line.y=element_blank())
 save(p,'B_direction_denominators',4.4,3.3)
})
# E. White-background spatial alternatives: same real cells, same ROI rule as v3.
block('E',function(){
 d<-read('day2_data/xenium_r1_cells.csv');stopifnot(nrow(d)==167780,!anyDuplicated(d$cell_id),all(is.finite(d$x)),all(is.finite(d$y)),!anyNA(d$cell_type))
 focus<-c('DCIS_2','Invasive_Tumor','Prolif_Invasive_Tumor');d$group<-ifelse(d$cell_type%in%focus,d$cell_type,'Other');d$tile<-paste(floor(d$x/1000),floor(d$y/1000),sep='_');tab<-table(d$tile,d$group);win<-names(which.max(apply(tab[,focus,drop=FALSE],1,min)));ij<-as.numeric(strsplit(win,'_',fixed=TRUE)[[1]]);r<-data.frame(xmin=ij[1]*1000,xmax=(ij[1]+1)*1000,ymin=ij[2]*1000,ymax=(ij[2]+1)*1000);source_csv(r,'E_ROI_bounds')
 pal<-c(Other='#CED1D4',DCIS_2='#008B95',Invasive_Tumor='#E6A12A',Prolif_Invasive_Tumor='#9C329A')
 map<-function(z,roi=FALSE){xr<-if(roi)c(r$xmin,r$xmax)else range(d$x);yr<-if(roi)c(r$ymin,r$ymax)else range(d$y);sb<-if(roi)200 else 1000;sx<-xr[1]+.055*diff(xr);sy<-yr[1]+.055*diff(yr)
 p<-ggplot(z,aes(x,y))+pt(data=subset(z,group=='Other'),colour=pal['Other'],size=if(roi).34 else .16,alpha=.8,stroke=0)+pt(data=subset(z,group%in%focus[1:2]),aes(colour=group),size=if(roi).52 else .23,alpha=.93,stroke=0)+pt(data=subset(z,group==focus[3]),aes(colour=group),size=if(roi).70 else .35,stroke=0)+scale_colour_manual(values=pal,breaks=focus,labels=c('DCIS 2','Invasive','Prolif. invasive'),drop=FALSE)+annotate('segment',x=sx,xend=sx+sb,y=sy,yend=sy,linewidth=.7,colour=INK)+annotate('text',x=sx+sb/2,y=sy+.035*diff(yr),label=if(roi)'200 \u00b5m'else'1 mm',size=2.6)+coord_equal(xlim=xr,ylim=yr,expand=FALSE)+labs(colour=NULL,title=if(roi)'Selected ROI'else'Breast cancer Xenium')+guides(colour=guide_legend(nrow=1,override.aes=list(size=2.4)))+theme_void(base_size=8,base_family=FONT)+theme(plot.title=element_text(size=9,face='bold'),legend.position='bottom',legend.text=element_text(size=7),plot.margin=margin(3,4,3,4))
 if(!roi)p<-p+geom_rect(data=r,aes(xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax),inherit.aes=FALSE,colour=INK,fill=NA,linetype=2,linewidth=.5);p}
 save(map(d),'E_breast_white_full',5,4.2);save(map(subset(d,tile==win),TRUE),'E_breast_white_ROI',3.5,3.6)
})
# F. Paired lung annotation maps. Exact ID matching and same grouping as Day 6.
block('F',function(){
 coord<-Sys.getenv('SR_LUNG_COORD','day6_data/lung_s1_STHELAR_cells.csv.gz');meta<-Sys.getenv('SR_LUNG_META','')
 if(!nzchar(meta)){cand<-c('day6_data/lung_s1_cell_metadata.parquet','day6_data/lung_s1_cell_metadata.csv','day6_data/lung_s1_cell_metadata.csv.gz','day6_data/lung_s1_cell_metadata(1).parquet');cand<-cand[file.exists(cand)];if(!length(cand))stop('Set SR_LUNG_META to the same metadata used in Day 6');meta<-cand[1]}
 d<-read(coord);m<-if(grepl('\\.parquet$',meta,ignore.case=TRUE)){if(!requireNamespace('arrow',quietly=TRUE))stop('Need arrow for parquet, or set SR_LUNG_META to CSV from same metadata');as.data.frame(arrow::read_parquet(meta))}else read(meta)
 stopifnot(all(c('cell_id','x_centroid','y_centroid')%in%names(d)),all(c('cell_id','cells_final_label_group','cells_singleR_group')%in%names(m)))
 d$cell_id<-trimws(as.character(d$cell_id));m$cell_id<-trimws(as.character(m$cell_id));stopifnot(!anyNA(d$cell_id),!anyNA(m$cell_id),!anyDuplicated(d$cell_id),!anyDuplicated(m$cell_id))
 idx<-match(m$cell_id,d$cell_id);collapse<-function(x){x<-trimws(as.character(x));x[x%in%c('Unknown','Less10','Stem_like')]<-'Other';x};ref<-collapse(m$cells_final_label_group);alt<-collapse(m$cells_singleR_group);ok<-!is.na(idx)&!is.na(ref)&!is.na(alt)&nzchar(ref)&nzchar(alt)&is.finite(d$x_centroid[idx])&is.finite(d$y_centroid[idx]);z<-data.frame(cell_id=m$cell_id[ok],x=d$x_centroid[idx[ok]],y=d$y_centroid[idx[ok]],ref=ref[ok],alt=alt[ok]);stopifnot(nrow(z)==160448,sum(z$ref!=z$alt)==64538)
 lev<-c('Epithelial','T_NK','Myeloid','Fibroblast_Myofibroblast','Blood_vessel','B_Plasma','Other','Specialized');stopifnot(all(c(z$ref,z$alt)%in%lev));pal<-setNames(c('#E3A13A','#6F51A8','#CE543E','#248F75','#358EB5','#3A5FAE','#A7A9AD','#CC77B6'),lev);labs0<-setNames(c('Epithelial','T/NK','Myeloid','Fibro/myofibro','Vascular','B/plasma','Other','Specialized'),lev)
 a<-rbind(data.frame(x=z$x,y=z$y,label=z$ref,annotation='Reference'),data.frame(x=z$x,y=z$y,label=z$alt,annotation='SingleR'));a$annotation<-factor(a$annotation,levels=c('Reference','SingleR'));a$label<-factor(a$label,levels=lev);xr<-range(d$x_centroid);yr<-range(d$y_centroid);sx<-xr[1]+.04*diff(xr);sy<-yr[1]+.04*diff(yr)
 mt<-theme_void(base_size=8,base_family=FONT)+theme(strip.text=element_text(face='bold',size=9),legend.position='bottom',legend.text=element_text(size=7),plot.margin=margin(3,3,3,3))
 p<-ggplot(a,aes(x,y,colour=label))+pt(size=.22,stroke=0,alpha=.88)+facet_wrap(~annotation,nrow=1)+scale_colour_manual(values=pal,labels=labs0,drop=FALSE)+coord_equal(xlim=xr,ylim=yr,expand=FALSE)+annotate('segment',x=sx,xend=sx+1000,y=sy,yend=sy,colour=INK,linewidth=.6)+annotate('text',x=sx+500,y=sy+.025*diff(yr),label='1 mm',size=2.4)+labs(colour=NULL)+guides(colour=guide_legend(nrow=2,override.aes=list(size=2)))+mt
 h<-max(2.4,3.3*diff(yr)/diff(xr)+.8);save(p,'F_paired_annotation_maps',7.1,h)
 z$disagree<-z$ref!=z$alt;z<-z[order(z$disagree),];p<-ggplot(z,aes(x,y,colour=disagree))+pt(size=.25,stroke=0,alpha=.8)+scale_colour_manual(values=c('FALSE'='#C9CED2','TRUE'=RED),labels=c('Agreement','Disagreement'))+coord_equal(xlim=xr,ylim=yr,expand=FALSE)+annotate('segment',x=sx,xend=sx+1000,y=sy,yend=sy,colour=INK,linewidth=.6)+annotate('text',x=sx+500,y=sy+.025*diff(yr),label='1 mm',size=2.4)+labs(colour=NULL)+guides(colour=guide_legend(override.aes=list(size=2)))+mt
 save(p,'F_spatial_annotation_disagreement',4.8,max(2,4.4*diff(yr)/diff(xr)+.55));source_csv(z,'F_exact_paired_cells')
})
# G. Distribution across 41 regions (each equal weight); pooled MAE shown separately.
block('G',function(){
 order0<-c('targeted','rate_matched','uniform_support','uniform','reference');labs0<-setNames(c('SpaRobustR','Rate matched','Uniform support','Uniform','No change'),order0);pal<-setNames(c(TEAL,PURPLE,'#7894AB','#9CAAB5','#B7BFC5'),order0)
 b<-subset(read('day7_results/summary_by_tile.csv'),radius==35 & delta==.25);p0<-subset(read('day7_results/summary_pooled.csv'),radius==35 & delta==.25);stopifnot(nrow(b)==205,all(table(b$method)==41),nrow(p0)==5,all(p0$n_pairs==380))
 b$method<-factor(b$method,levels=order0);p0$method<-factor(p0$method,levels=order0);source_csv(b,'G_tile_errors');source_csv(p0,'G_pooled_performance')
 p<-ggplot(b,aes(method,MAE,colour=method))+geom_boxplot(aes(fill=method),width=.48,alpha=.13,outlier.shape=NA,linewidth=.4)+geom_point(position=position_jitter(width=.11,height=0,seed=42),size=1.35,alpha=.70)+scale_colour_manual(values=pal,guide='none')+scale_fill_manual(values=pal,guide='none')+scale_x_discrete(labels=labs0)+labs(x=NULL,y='MAE per held-out region')+theme(axis.text.x=element_text(angle=35,hjust=1))
 save(p,'G_region_error_distribution',3.9,3.15)
 a<-subset(read('day7_results/shared_label_associations.csv'),radius==35 & abs(score_reference)>=.25);stopifnot(nrow(a)==380);a$gain<-abs(a$score_rate_matched-a$score_observed_alt)-abs(a$score_targeted-a$score_observed_alt);a$stratum<-ifelse(a$gain>0,'Lower error',ifelse(a$gain<0,'Higher error','Tie'));source_csv(a,'G_association_error_gain');
 # ECDF: all 380 paired associations, no significance or independent-patient claim.
 q<-do.call(rbind,lapply(order0,function(k){col<-switch(k,targeted='score_targeted',rate_matched='score_rate_matched',uniform_support='score_uniform_support',uniform='score_uniform',reference='score_reference');data.frame(method=k,error=abs(a[[col]]-a$score_observed_alt))}));q$method<-factor(q$method,levels=order0);stopifnot(all(is.finite(q$error)));source_csv(q,'G_association_absolute_errors')
 p<-ggplot(q,aes(error,colour=method))+stat_ecdf(geom='step',linewidth=.65,pad=FALSE)+scale_colour_manual(values=pal,labels=labs0)+scale_y_continuous(labels=scales::label_percent())+labs(x='Absolute prediction error',y='Cumulative associations',colour=NULL)+theme(legend.position='bottom',legend.text=element_text(size=7))+guides(colour=guide_legend(nrow=2))
 save(p,'G_prediction_error_ECDF',4.4,3.3)
})
writeLines(c('Bioinformatics-inspired alternatives. All numeric panels use previous data.','B includes all 10 observed first-failure events; no-failure/not-evaluated context retained in v3 heatmaps.','E ROI is a selected illustrative region. F paired maps descriptive, not ground truth.','G region distributions are descriptive: one section, correlated regions; no significance tests. Pooled MAE retained separately in v3.','Errors:',errors,capture.output(sessionInfo())),file.path(OUT,'figure_run_log.txt'))
if(length(errors))stop('Some blocks failed: ',paste(errors,collapse='; '))
message('Done: ',normalizePath(OUT))
