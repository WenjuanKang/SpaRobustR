# Run from analysis/. Reconstructed from the original Day 2 preprocessing.
stopifnot(requireNamespace("readxl", quietly=TRUE))
p <- "day2_data"
d0 <- read.csv(file.path(p,"xe1_cells.csv.gz"), stringsAsFactors=FALSE,
               colClasses=c(cell_id="character"))
a <- as.data.frame(readxl::read_excel(file.path(p,"Cell_Barcode_Type_Matrices.xlsx"),
                   sheet="Xenium R1 Fig1-5 (supervised)", col_types="text"))
stopifnot(all(c("cell_id","x_centroid","y_centroid") %in% names(d0)),
          all(c("Barcode","Cluster") %in% names(a)))
id <- trimws(as.character(d0$cell_id))
aid <- trimws(as.character(a$Barcode))
stopifnot(!anyNA(id), !anyNA(aid), !anyDuplicated(id), !anyDuplicated(aid))
i <- match(id,aid)
label <- trimws(as.character(a$Cluster[i]))
keep <- !is.na(label)&nzchar(label)&is.finite(d0$x_centroid)&is.finite(d0$y_centroid)
qc <- data.frame(Total_cells=nrow(d0),Annotation_cells=nrow(a),
                 Matched_IDs=sum(!is.na(i)),Usable_cells=sum(keep),
                 Excluded_cells=sum(!keep),Usable_fraction=mean(keep))
write.csv(qc,file.path(p,"matching_QC.csv"),row.names=FALSE)
stopifnot(mean(keep)>=.95)
d <- data.frame(cell_id=id[keep],sample_id="Janesick_Xenium_R1",
                x=d0$x_centroid[keep],y=d0$y_centroid[keep],cell_type=label[keep])
write.csv(d,file.path(p,"xenium_r1_cells.csv"),row.names=FALSE)
ct <- as.data.frame(table(d$cell_type)); names(ct)<-c("cell_type","n_cells")
ct<-ct[order(-ct$n_cells),]; ct$fraction<-ct$n_cells/nrow(d)
write.csv(ct,file.path(p,"celltype_counts.csv"),row.names=FALSE)
tile<-paste(floor(d$x/1000),floor(d$y/1000),sep="_")
chosen<-names(which.max(table(tile)))
roi<-d[tile==chosen,]
write.csv(roi,file.path(p,"xenium_r1_ROI.csv"),row.names=FALSE)
write.csv(data.frame(tile=chosen,n_cells=nrow(roi),n_celltypes=length(unique(roi$cell_type)),
                     xmin=min(roi$x),xmax=max(roi$x),ymin=min(roi$y),ymax=max(roi$y)),
          file.path(p,"ROI_QC.csv"),row.names=FALSE)
print(qc); print(table(roi$cell_type))
