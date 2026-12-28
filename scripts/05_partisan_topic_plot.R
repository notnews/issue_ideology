"

Plot Partisanship of Agendas
Plot over time also (for fun)

"

# Run from the repository root.
source("scripts/agenda_weights.R")
library(tidyr)
library(readr)

read_speech <- function(cong) {
  path <- sprintf("tabs/pol_pred/congress_%s_predict_major_label.csv", cong)
  input <- if (file.exists(path)) path else unz(paste0(path, ".zip"), basename(path))
  rows <- read.csv(input, colClasses=c(text="NULL"))
  rows <- subset(rows, party %in% c(100, 200))
  stopifnot(all(rows$cong_number == cong))
  rows[c("cong_number", "party", "topic")]
}
pol_pred <- do.call(rbind, lapply(107:112, read_speech))
# Use whole Congresses, with 2007-08 in the earlier period.
period <- ifelse(pol_pred$cong_number >= 111, "Obama", "Bush")
weights <- party_weights(period, pol_pred$party, pol_pred$topic)
pt_pcw <- as.data.frame(as.table(weights), stringsAsFactors=FALSE)
names(pt_pcw) <- c("obama", "topic", "rep_share")
pt_pcw$dem_share <- 1 - pt_pcw$rep_share
pol_topic <- read_csv("data/cong_bills/topic_code.csv")
pt_pcw$majt <- pol_topic$topic[match(pt_pcw$topic, pol_topic$code)]
stopifnot(!anyNA(pt_pcw$majt))

# Wide to long 
pt_l <- gather(pt_pcw, party, value=share, dem_share, rep_share)
pt_l$party <- ifelse(pt_l$party=="rep_share", "R", "D")

# Plot
library(grid)
library(scales)
library(ggplot2)

pt_l <- subset(pt_l, !is.na(pt_l$share) & pt_l$majt!='Other, Miscellaneous, and Human Interest')
ordering <- subset(pt_l, party=="D" & obama=="Bush")
pt_l$majt <- factor(pt_l$majt, levels=union(ordering$majt[order(ordering$share)], pt_l$majt))

# Plot
ggplot(pt_l, aes(x=majt, y=share, fill=party)) +
scale_fill_manual(values=c("#aaaaee", '#eeaaaa')) +
geom_bar(stat='identity') +
scale_y_continuous(labels = percent_format(), expand=c(0,0)) + 
geom_hline(yintercept=.5, linetype = 'dashed') +
theme_minimal() +
coord_flip() + 
xlab("") + 
ylab('Share of Issue Related Speech') +
theme(panel.grid.major.y = element_line(colour = "#e3e3e3", linetype = "dotted"),
      panel.grid.minor.x = element_blank(),
      panel.grid.major.x = element_line(colour = "#f1f1f1", linetype = "solid"),
      panel.border       = element_blank(),
      panel.margin = unit(1.1, "lines"),
      plot.margin = unit(c(0,0,0,0), "mm"),
      legend.position  = "none",
      legend.key       = element_blank(),
      legend.key.width = unit(1,"cm"),
      title        = element_text(size=8),
      axis.title   = element_text(size=7),
      axis.text    = element_text(size=7),
      axis.ticks.y = element_blank(),
      axis.ticks.x = element_line(colour = '#f1f1f1'),
      strip.text.x =  element_text(size=9),
      legend.text=element_text(size=8))  + 
facet_wrap(~ obama, ncol=2, drop = TRUE) 
ggsave("figs/major_by_obama.pdf", width=7, height=4)


