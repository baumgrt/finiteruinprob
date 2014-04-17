\name{rriskproc}
\alias{rriskproc}

\title{Simulation of a risk process that is perturbed by a Wiener process}

\description{
This function simulates paths of a compound Poisson risk process that is
perturbed by a Wiener process.  Multiple paths can be simulated
simultaneously.
}

\usage{
rriskproc(m = 1000L, window = c(0, 1), num = 1L,
          sigma = 1, freq = 1, drift = 0, jumpdist, ...)
}

\arguments{
  \item{m}{Number of sample points for each path}
  \item{window}{Beginning and end of the time window}
  \item{num}{Number of paths to be simulated}
  \item{sigma}{Volatility of the Wiener process}
  \item{freq}{Frequency of the claims}
  \item{drift}{Drift (premium intensity) of the process}
  \item{jumpdist}{A function that returns realizations of the claim
      distribution, e. g. \code{\link[stats]{rexp}}}
  \item{\dots}{Additional arguments for \code{jumpdist}}
}

\details{
    It is assumed that the function specified for \code{jumpdist} behaves
    similarly to \code{\link[stats]{rexp}}.  The first of its arguments
    determines the number of simulated random variables that are returned and
    hence it is expected that the return value is a numeric vector of this
    length.
}

\value{
    A \link[=ts]{time-series object}/\link[stats:ts]{time-series object} containing the simulated sample path(s).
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
\code{\link[sdprisk]{rhypoexp}}
}

\examples{
    rriskproc(m        = 1001,
              window   = c(0, 5),
              num      = 1,
              sigma    = sqrt(0.4),
              freq     = 1,
              drift    = 2,
              jumpdist = sdprisk::rhypoexp,
              rate     = c(1, 10))
}

% Add one or more standard keywords, see file 'KEYWORDS' in the
% R documentation directory.
\keyword{ ~kwd1 }
\keyword{ ~kwd2 }% __ONLY ONE__ keyword per line
