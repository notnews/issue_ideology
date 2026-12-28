"
Plot Partisanship of Agendas
Plot over time also (for fun)

"

# Run from the repository root.
source("scripts/agenda_weights.R")
library(dplyr)
library(readr)
pol_pred2 <- read_csv("tabs/pol_pred/pol_topic_pred_notext.csv")
weights <- party_weights(pol_pred2$cong, pol_pred2$party, pol_pred2$min)

# Media pred
media_pred <- read_csv(file="tabs/media_pred/media_topic_pred.csv")

# Take out weird year
media_pred <- subset(media_pred, media_pred$year < 3000)

# Between 2003 and 2012
media_pred <- subset(media_pred, media_pred$year > 2002 & media_pred$year < 2013)

# Take out some channels"
media_pred <- subset(media_pred, channel_reg %in% c("CNN", "FOXNEWS", "MSNBC"))

# Create by cong
media_pred$cong <- NA
media_pred$cong[media_pred$year > 2000 & media_pred$year < 2003] <- "107"
media_pred$cong[media_pred$year > 2002 & media_pred$year < 2005] <- "108"
media_pred$cong[media_pred$year > 2004 & media_pred$year < 2007] <- "109"
media_pred$cong[media_pred$year > 2006 & media_pred$year < 2009] <- "110"
media_pred$cong[media_pred$year > 2008 & media_pred$year < 2011] <- "111"
media_pred$cong[media_pred$year > 2010 & media_pred$year < 2013] <- "112"

med_pred3 <- media_pred
med_pred3$show_reg[grep("WOLF|Situation|SITUA", med_pred3$show_reg)] <- "Wolf Blitzer"
med_pred3$show_reg[grep("MADD|Maddow", med_pred3$show_reg)] <- "Rachel Maddow"
med_pred3$show_reg[grep("BEC|Bec", med_pred3$show_reg)] <- "Glenn Beck"
med_pred3$show_reg[grep("HANN|Hann", med_pred3$show_reg)] <- "Hannity"
med_pred3$show_reg[grep("Greta|GRETA", med_pred3$show_reg)] <- "Greta Van Susteren"
med_pred3$show_reg[grep("Keith|KEITH|COUNTDOWN", med_pred3$show_reg)] <- "Countdown Keith Olbermann"
med_pred3$show_reg[grep("OReilly|OREI", med_pred3$show_reg)] <- "O'Reilly Factor"
med_pred3$show_reg[grep("COOPER|Coop", med_pred3$show_reg)] <- "Anderson Cooper"
med_pred3$show_reg[grep("MATTH|Matt|HARD", med_pred3$show_reg)] <- "Chris Matthews"
med_pred3$show_reg[grep("ED S|Ed S", med_pred3$show_reg)] <- "Ed Show"
med_pred3$show_reg[grep("Hayes|HAYES", med_pred3$show_reg)] <- "Up W/Chris Hayes"
med_pred3$show_reg[grep("Shep|SHEP", med_pred3$show_reg)] <- "Studio B Shepard Smith"
med_pred3$show_reg[grep("Lou|LOU", med_pred3$show_reg)] <- "Lou Dobbs"

pp1 <- agenda_score(med_pred3, "show_reg", weights)

shows <- c("CNN Newsroom", "Lou Dobbs", "Wolf Blitzer", "Glenn Beck", "Hannity", "Greta Van Susteren", "Countdown Keith Olbermann", "O'Reilly Factor", "Chris Matthews", "Up W/Chris Hayes")

pp2 <- subset(pp1, show_reg %in% shows)
pp3 <- pp2[,c(1,3)]  %>% group_by(show_reg) %>% summarise(means=mean(means))

pp3$show_reg <- factor(pp3$show_reg)
pp3$show_reg <-  factor(pp3$show_reg, levels(pp3$show_reg)[order(pp3$means)])

# Load libs
library(grid)
library(scales)
library(ggplot2)

ggplot(pp3, aes(show_reg, means)) + 
geom_point() +
coord_flip() + 
theme_minimal() +
labs(y="Extent of Republican Slant of Agenda",x=NULL) +
theme(panel.grid.major.y = element_line(colour = "#e3e3e3", linetype = "dotted"),
      panel.grid.minor.x = element_blank(),
      panel.grid.major.x = element_line(colour = "#f1f1f1", linetype = "solid"),
      panel.border       = element_blank(),
      legend.position  = "bottom",
      legend.key       = element_blank(),
      legend.key.width = unit(.2,"cm"),
      title        = element_text(size=9),
      axis.title   = element_text(size=10),
      axis.text    = element_text(size=10),
      axis.ticks.y = element_blank(),
      axis.ticks.x = element_line(colour = '#f1f1f1'),
      strip.background = element_rect(fill = 'white', color='white'),
      strip.text.x =  element_text(size=9))
ggsave("figs/partisanship_of_agenda.pdf")



#  By Channel (WEIRD RESULTS --- MESSY SHOW CODING TO BLAME)
# ~~~~~~~~~~~~~~----------------------------------------------
# Media pred
media_pred <- read_csv(file="tabs/media_pred/media_topic_pred.csv")

# Take out weird year
media_pred <- subset(media_pred, media_pred$year < 3000)

# Between 2003 and 2012
media_pred <- subset(media_pred, media_pred$year > 2002 & media_pred$year < 2013)

# Take out some channels"
media_pred <- subset(media_pred, channel_reg %in% c("ABC", "CBS", "CNBC", "CNN", "FOXNEWS", "MSNBC"))

# Create by cong
media_pred$cong <- NA
media_pred$cong[media_pred$year > 2000 & media_pred$year < 2003] <- "107"
media_pred$cong[media_pred$year > 2002 & media_pred$year < 2005] <- "108"
media_pred$cong[media_pred$year > 2004 & media_pred$year < 2007] <- "109"
media_pred$cong[media_pred$year > 2006 & media_pred$year < 2009] <- "110"
media_pred$cong[media_pred$year > 2008 & media_pred$year < 2011] <- "111"
media_pred$cong[media_pred$year > 2010 & media_pred$year < 2013] <- "112"

pp1 <- agenda_score(media_pred, "channel_reg", weights)
pp4 <- aggregate(means ~ channel_reg, pp1, mean)

ggplot(pp4, aes(channel_reg, means)) +
geom_point() +
coord_flip() + 
theme_minimal() +
labs(y="Extent of Republican Slant of Agenda",x=NULL) +
theme(panel.grid.major.y = element_line(colour = "#e3e3e3", linetype = "dotted"),
      panel.grid.minor.x = element_blank(),
      panel.grid.major.x = element_line(colour = "#f1f1f1", linetype = "solid"),
      panel.border       = element_blank(),
      legend.position  = "bottom",
      legend.key       = element_blank(),
      legend.key.width = unit(.2,"cm"),
      title        = element_text(size=9),
      axis.title   = element_text(size=10),
      axis.text    = element_text(size=10),
      axis.ticks.y = element_blank(),
      axis.ticks.x = element_line(colour = '#f1f1f1'),
      strip.background = element_rect(fill = 'white', color='white'),
      strip.text.x =  element_text(size=9))
ggsave("figs/partisanship_of_agenda_channels.pdf")

# Plot the Congress-level channel scores.
ggplot(pp1, aes(x=as.numeric(cong), y=means, color=channel_reg)) +
geom_line() +
scale_y_continuous() + 
coord_flip() +
theme_bw() +
ylab("Republican Slant of Agenda by Channel") +
xlab('') +
    theme(legend.position='bottom',
        panel.border = element_blank(),
        axis.ticks.y=element_blank(),
        panel.grid = element_blank())
ggsave("figs/partisan_agenda.pdf", width=6.5)
