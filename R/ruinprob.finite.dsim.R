ruinprob.finite.dsim <- function(x, Z) {
    res <- sweep(apply(rowMeans(outer(X   = x,
                                      Y   = apply(Z, 2L, cummax) - Z,
                                      FUN = '<='),
                                na.rm = TRUE,
                                dims  = 2L),
                       MARGIN = 1L,
                       FUN    = cumsum),
                 MARGIN = 1L,
                 STATS  = time(Z),
                 FUN    = '/') * deltat(Z)
    dimnames(res) <- list(time(Z), x)
    return(res)
}
