# Each party's topic frequency uses its own speech total for this period.
party_weights <- function(period, party, topic) {
  codes <- c("100"="D", "200"="R", Democrat="D", Republican="R", D="D", R="R")
  side <- unname(codes[as.character(party)])
  stopifnot(!anyNA(side), !anyNA(period), !anyNA(topic))
  counts <- table(as.character(period), as.character(topic),
                  factor(side, levels=c("D", "R")))
  stopifnot(all(margin.table(counts, c(1, 3)) > 0))
  freq <- prop.table(counts, c(1, 3))
  # A topic absent from both parties has no estimated weight.
  r <- freq[, , "R", drop=FALSE]
  weights <- r / (r + freq[, , "D", drop=FALSE])
  matrix(weights, nrow=nrow(counts), dimnames=dimnames(counts)[1:2])
}

agenda_score <- function(media, outlet, weights) {
  stopifnot(!anyNA(media[[outlet]]))
  i <- match(media$cong, rownames(weights))
  j <- match(media$min, colnames(weights))
  score <- weights[cbind(i, j)]
  # Dropping unsupported topics would silently change the denominator.
  if (anyNA(score)) stop("Missing party weight for a media Congress/topic")
  by <- media[c(outlet, "cong")]
  aggregate(list(means=score), by, mean)
}
