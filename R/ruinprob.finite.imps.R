# TODO:
#  (a) Merge the auxiliary functions into the main function.
#  (b) Keep the auxiliary functions, but don't export them (no user-visibility, only
#      accessible through :::)


## Model parameters under the exponentially tilted measure (with tilting
## parameter theta)
tilt <- function(model, theta) {
    stopifnot(names(model) %in% c('premium', 'freq', 'variance', 'rates'))
    list(premium  = model$premium - theta * model$variance,
         freq     = model$freq * mgfhypoexp(theta, model$rates, 0L),
         variance = model$variance,
         rates    = model$rates - theta)
}

## Use this library to compute the exact probability of ruin in the infinite
## time horizon
# psi.inf <- function(model) {
#     stopifnot(names(model) %in% c('premium', 'freq', 'variance', 'rates'))
#     sdprisk::hypoexpRuinprob(riskproc(claiminfo(hypoexp = list(rates = model$rates)),
#                                       premium  = model$premium,
#                                       freq     = model$freq,
#                                       variance = model$variance))[['psi']]
# }


## Wrapper function for easier simulation
rpsim <- function(model) {
    stopifnot(names(model) %in% c('premium', 'freq', 'variance', 'rates'))
    function(timehoriz, num = 8L, m = 1001L) {
        num <- as.integer(num)
        rriskproc(m        = m,
                  window   = c(0.0, timehoriz),
                  num      = num,
                  sigma    = sqrt(model$variance),
                  freq     = model$freq,
                  drift    = model$premium,
                  jumpdist = rhypoexp,
                  rate     = model$rates)
    }
}


## CGF (and its derivatives) of the aggregate loss process at time 1.0
K <- function(model) {
    function(x, difforder = 0L) {
        mx <- sdprisk::mgfhypoexp(x         = x,
                                  rate      = model$rates,
                                  difforder = difforder)

        difforder <- match(difforder, 0L:2L, 4L)
        is.na(x)  <- vapply(x >= min(model$rates), isTRUE, logical(1L))

        drop(crossprod(c(model$freq, model$premium, model$variance),
                       switch(difforder,
                              rbind(mx - 1.0,    -x,   0.5 * x^2.0),
                              rbind(mx,        -1.0,             x),
                              rbind(mx,         0.0,           1.0))))
    }
}


## Auxiliary coefficients
alpha <- function(model) {
    KL1     <- K(model)
    adjcoef <- uniroot(f         = KL1,
                       interval  = c(.Machine$double.eps^0.75,
                                     min(model$rates) - .Machine$double.eps),
                       difforder = 0L,
                       tol       = .Machine$double.eps)$root

    bound <- 1.0 / KL1(adjcoef, 1L)

    ## y = horizon / x
    function(y) {
        if (y > bound) {
            return(c(par   = -adjcoef,
                     value = 0.0))
        } else {
            alpha <- optim(par    = 0.0,
                           fn     = function(arg) KL1(arg, 0L) - arg / y,
                           gr     = function(arg) KL1(arg, 1L) - 1.0 / y,
                           method = 'BFGS')[['par']]
            return(c(par   = -alpha,
                     value = KL1(alpha)))
        }
    }
}

psi.hat <- function(x, timehoriz, model, diag = FALSE, ...) {
    aux   <- alpha(model)(timehoriz / x)
    model <- tilt(model, -aux[1L])

    Y <- rpsim(model)(timehoriz = timehoriz, ...)

    ind <- apply(X      = Y,
                 MARGIN = 2L,
                 FUN    = function(arg) {
                     tryCatch(expr    = min(which(arg + x <= 0.0)),
                              warning = function(w) NA_integer_,
                              error   = function(e) NA_integer_)
                 })

    LT <- rbind(-Y[cbind(ind, seq_len(ncol(Y)))],
                time(Y)[ind])

    val             <- exp(drop(crossprod(aux, LT)))
    val[is.na(val)] <- 0.0

    psi <- mean(val * vapply(LT[2L, ] <= timehoriz,
                             isTRUE,
                             logical(1L)))

    if (diag) {
        return(list(psi = psi,
                    LT  = LT,
                    Y   = Y,
                    par = c(x = x,
                            t = timehoriz),
                    val = val,
                    ind = ind,
                    aux = aux))
    } else {
        return(list(psi = psi,
                    LT  = LT))
    }
}
