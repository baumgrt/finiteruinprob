\name{ruinprob.finite.sdp}
\alias{ruinprob.finite.sdp}
%- Also NEED an '\alias' for EACH other topic documented here.
\title{
%%  ~~function to do ... ~~
}
\description{
%%  ~~ A concise (1-5 lines) description of what the function does. ~~
}
\usage{
ruinprob.finite.sdp(mgf, mgf.d1, mgf.d2, premium, freq, variance, endpoint, hypoexp, verbose = FALSE)
}
%- maybe also 'usage' for other objects documented here.
\arguments{
  \item{mgf}{
%%     ~~Describe \code{mgf} here~~
}
  \item{mgf.d1}{
%%     ~~Describe \code{mgf.d1} here~~
}
  \item{mgf.d2}{
%%     ~~Describe \code{mgf.d2} here~~
}
  \item{premium}{
%%     ~~Describe \code{premium} here~~
}
  \item{freq}{
%%     ~~Describe \code{freq} here~~
}
  \item{variance}{
%%     ~~Describe \code{variance} here~~
}
  \item{endpoint}{
%%     ~~Describe \code{endpoint} here~~
}
  \item{hypoexp}{
%%     ~~Describe \code{hypoexp} here~~
}
  \item{verbose}{
%%     ~~Describe \code{verbose} here~~
}
}
\details{
%%  ~~ If necessary, more details than the description above ~~
}
\value{
%%  ~Describe the value returned
%%  If it is a LIST, use
%%  \item{comp1 }{Description of 'comp1'}
%%  \item{comp2 }{Description of 'comp2'}
%% ...
}
\references{
%% ~put references to the literature/web site here ~
}
\author{
%%  ~~who you are~~
}
\note{
%%  ~~further notes~~
}

%% ~Make other sections like Warning with \section{Warning }{....} ~

\seealso{
%% ~~objects to See Also as \code{\link{help}}, ~~~
}
\examples{
##---- Should be DIRECTLY executable !! ----
##-- ==>  Define data, use random,
##--	or do  help(data=index)  for the standard data sets.

## The function is currently defined as
function (mgf, mgf.d1, mgf.d2, premium, freq, variance, endpoint, 
    hypoexp, verbose = FALSE) 
{
    if (missing(endpoint) || is.null(endpoint) || !is.finite(endpoint)) {
        endpoint <- 1e+06
        warning(sQuote("endpoint"), " missing or invalid, using ", 
            endpoint, " as a substitute.")
    }
    if ("difforder" \%in\% names(formals(mgf))) {
        MX <- mgf
    }
    else {
        whichmissing <- c(missing(mgf.d1), missing(mgf.d2))
        if (any(whichmissing)) {
            if (whichmissing[1L]) {
                mgf.d1 <- function(x) {
                  drop(diag(numDeriv::grad(mgf, x)))
                }
                mgf.d2 <- function(x) {
                  drop(diag(numDeriv::hessian(mgf, x)))
                }
            }
            else if (whichmissing[2L]) {
                mgf.d2 <- function(x) {
                  drop(diag(numDeriv::grad(mgf.d1, x)))
                }
            }
        }
        MX <- function(x, difforder = 0L) {
            switch(match(difforder, 0L:2L, 4L), mgf(x), mgf.d1(x), 
                mgf.d2(x), rep.int(NA_real_, length(x)))
        }
    }
    .mu <- MX(0, 1L)
    .p <- 1 - freq * .mu/premium
    .q <- freq * .mu/premium
    .beta <- premium/(freq * .mu) - 1
    .zeta <- 2 * premium/variance
    eps <- 1e-04
    k <- function(x, difforder = 0L) {
        is.na(x) <- vapply(x > endpoint, isTRUE, logical(1L))
        switch(match(difforder, 0L:2L, 4L), 0.5 * variance^2 * 
            x^2 - premium * x + freq * (MX(x, 0L) - 1), variance^2 * 
            x - premium + freq * MX(x, 1L), variance^2 + freq * 
            MX(x, 2L), rep.int(NA_real_, length(x)))
    }
    beta.zero <- optim(par = 0, fn = function(x) k(x, 0L), gr = function(x) k(x, 
        1L), method = "BFGS")[c("par", "value")]
    alpha.zero <- -beta.zero$value
    beta.zero <- beta.zero$par
    rtmp <- uniroot(f = k, lower = beta.zero, upper = endpoint - 
        eps^2)$root
    .adjcoef <- uniroot(f = k, lower = 0.9 * rtmp, upper = min(1.1 * 
        rtmp, endpoint - eps^2), tol = .Machine$double.eps^0.5)$root
    KL <- function(x, difforder = 0L) {
        difforder <- match(difforder, 0L:2L, 4L)
        calc <- function(x) {
            is.na(x) <- (x > .adjcoef - eps)
            mgf.x <- MX(x, 0L)
            if (difforder >= 2L) {
                mgf.d1.x <- MX(x, 1L)
            }
            if (difforder >= 3L) {
                mgf.d2.x <- MX(x, 2L)
            }
            switch(difforder, {
                res <- .p * x/(x - x^2/.zeta + .q/.mu * (1 - 
                  mgf.x))
                is.na(res) <- is.nan(res)
                is.na(res) <- (res < 0)
                log(res)
            }, {
                (x^2 * .mu + .q * .zeta - .q * .zeta * mgf.x + 
                  x * mgf.d1.x * .q * .zeta)/(x * .zeta * .mu - 
                  x^2 * .mu + .q * .zeta - .q * .zeta * mgf.x)/x
            }, {
                -(-2 * x * .zeta^2 * .mu * .q * mgf.x + 2 * x^2 * 
                  .zeta^2 * .mu * mgf.d1.x * .q + 4 * x^2 * .mu * 
                  .q * .zeta * mgf.x - 4 * x^3 * .mu * mgf.d1.x * 
                  .q * .zeta - 2 * .q^2 * .zeta^2 * mgf.x + .q^2 * 
                  .zeta^2 * mgf.x^2 - mgf.d2.x * .q * .zeta^2 * 
                  x^3 * .mu + mgf.d2.x * .q * .zeta * x^4 * .mu + 
                  x^2 * mgf.d2.x * .q^2 * .zeta^2 * mgf.x + 2 * 
                  x * .zeta^2 * .mu * .q - 4 * x^2 * .mu * .q * 
                  .zeta - x^2 * mgf.d1.x^2 * .q^2 * .zeta^2 - 
                  x^2 * mgf.d2.x * .q^2 * .zeta^2 - x^4 * .mu^2 + 
                  .q^2 * .zeta^2)/(-x * .zeta * .mu + x^2 * .mu - 
                  .q * .zeta + .q * .zeta * mgf.x)^2/x^2
            }, {
                NA_real_
            })
        }
        exactval <- c(0, rep.int(NA_real_, 3L))[difforder]
        .eps <- eps * c(1, 2, 10, 10)[difforder]
        badx <- vapply(abs(x) < .eps, isTRUE, logical(1L))
        val <- calc(x)
        val[badx] <- approx(x = c(-.eps, .eps, 0), y = c(calc(c(-.eps, 
            .eps)), exactval), xout = x[badx])$y
        return(val)
    }
    K.tilde <- function(x) {
        check <- vapply(Map(all.equal, x, c(0, 0)), isTRUE, logical(1L))
        if (all(check)) {
            res <- -0.5 * k(0, 2L)/k(0, 1L)
        }
        else {
            if (isTRUE(Reduce(all.equal, x))) {
                res <- (k(x[1L], 0L)/(x[1L] * k(x[1L], 1L)) - 
                  1)/x[1L]
            }
            else {
                kval <- k(x, 0L) * c(-1, 1)
                nume <- -kval/x
                if (Reduce(xor, check)) {
                  nume[check] <- k(x[check], 1L) * c(1, -1)[check]
                }
                res <- sum(nume)/sum(kval)
            }
        }
        is.na(res) <- (res <= 0) || !is.finite(res)
        return(log(res))
    }
    K.tilde.opt <- function(x, target) {
        K.tilde(x) - drop(crossprod(c(-k(x[1L], 0L), x[2L]), 
            target))
    }
    psi <- function(x, t) {
        target <- c(t, x)
        res <- list(optim(par = c(-0.5, -0.5), fn = K.tilde.opt, 
            gr = NULL, target = target, method = "BFGS", hessian = TRUE), 
            optim(par = -0.5, fn = function(x) K.tilde.opt(c(0, 
                x), target), gr = NULL, method = "BFGS", hessian = TRUE), 
            optim(par = 0, fn = function(x) KL(x, 0L) - x * target[2L], 
                gr = function(x) KL(x, 1L) - target[2L], method = "BFGS", 
                hessian = TRUE))
        names(res) <- c("bivariate", "condition", "infinite")
        res <- lapply(res, `[`, c("par", "value", "hessian"))
        res[[c("bivariate", "hessian")]] <- det(res[[c("bivariate", 
            "hessian")]]/((-k(res[[c("bivariate", "par")]][1L], 
            1L))^matrix(c(2, 1, 1, 0), 2L, 2L)))
        res[[c("bivariate", "par")]][[1L]] <- -k(res[[c("bivariate", 
            "par")]][1L], 0L)
        res[[c("condition", "hessian")]] <- drop(res[[c("condition", 
            "hessian")]])
        res[[c("infinite", "hessian")]] <- drop(res[[c("infinite", 
            "hessian")]])
        s.fin <- sqrt(res[[c("bivariate", "hessian")]]/res[[c("condition", 
            "hessian")]]) * res[[c("bivariate", "par")]][1L]
        r.fin <- sign(res[[c("bivariate", "par")]][1L]) * sqrt(2 * 
            (res[[c("condition", "value")]] - res[[c("bivariate", 
                "value")]]))
        z.fin <- r.fin + log(s.fin/r.fin)/r.fin
        psi.fin <- pnorm(r.fin) + (1/r.fin - 1/s.fin) * dnorm(r.fin)
        psi.fin.star <- pnorm(z.fin)
        s.inf <- res[[c("infinite", "par")]] * sqrt(res[[c("infinite", 
            "hessian")]])
        r.inf <- sign(res[[c("infinite", "par")]]) * sqrt(-2 * 
            res[[c("infinite", "value")]])
        z.inf <- r.inf + log(s.inf/r.inf)/r.inf
        psi.inf <- pnorm(r.inf, lower.tail = FALSE) - (1/r.inf - 
            1/s.inf) * dnorm(r.inf)
        psi.inf.star <- pnorm(z.inf, lower.tail = FALSE)
        psi <- psi.inf * psi.fin
        psi.star <- psi.inf.star * psi.fin.star
        if (verbose) {
            return(structure(.Data = list(psi = psi, psi.star = psi.star), 
                inf = list(psi.inf = psi.inf, psi.inf.star = psi.inf.star), 
                fin = list(psi.fin = psi.fin, psi.fin.star = psi.fin.star), 
                diag = list(sdp = res, s.inf = s.inf, r.inf = r.inf, 
                  z.inf = z.inf, s.fin = s.fin, r.fin = r.fin, 
                  z.fin = z.fin)))
        }
        else {
            return(list(psi = psi, psi.star = psi.star))
        }
    }
    if (verbose) {
        return(structure(.Data = psi, diag = list(k = k, KL = KL, 
            K.tilde = K.tilde, K.tilde.opt = K.tilde.opt, premium = premium, 
            freq = freq, variance = variance, endpoint = endpoint, 
            alpha.zero = alpha.zero, beta.zero = beta.zero, adjcoef = .adjcoef, 
            eps = eps)))
    }
    else {
        return(psi)
    }
  }
}
% Add one or more standard keywords, see file 'KEYWORDS' in the
% R documentation directory.
\keyword{ ~kwd1 }
\keyword{ ~kwd2 }% __ONLY ONE__ keyword per line
