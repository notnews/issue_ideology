source("scripts/agenda_weights.R")

# D:R speech totals are 2:4 and 4:2. Topic A has opposite party emphasis.
period <- rep(108:109, each=6)
party <- c(100, 100, 200, 200, 200, 200, 100, 100, 100, 100, 200, 200)
topic <- c("A", "B", "A", "A", "A", "B", "A", "A", "A", "B", "A", "B")
w <- party_weights(period, party, topic)
stopifnot(all.equal(unname(w[, "A"]), c(.6, .4)))
news <- data.frame(cong=c(109, 108, 108, 108), min=c("A","B","A","A"),
                   show_reg=c("one","two","one","two"))
scores <- agenda_score(news, "show_reg", w[2:1, 2:1])
stopifnot(all.equal(scores$means, c(.6, (.6 + 1/3)/2, .4)))
news$min[1] <- "unknown"
stopifnot(inherits(try(agenda_score(news, "show_reg", w), silent=TRUE), "try-error"))
news$min[1] <- "A"
news$cong[1] <- 112
stopifnot(inherits(try(agenda_score(news, "show_reg", w), silent=TRUE), "try-error"))
stopifnot(inherits(try(party_weights(108, 100, "A"), silent=TRUE), "try-error"))
