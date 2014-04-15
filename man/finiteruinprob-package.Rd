\encoding{UTF-8}

\name{finiteruinprob-package}
\alias{finiteruinprob-package}
\alias{finiteruinprob}

\docType{package}

\title{Computation of the probability of ruin within a finite time horizon}

\description{
In the \enc{Cramér}{Cramer}--Lundberg risk process perturbed by a Wiener
process, this packages provides approximations to the probability of ruin
within a finite time horizon.  Currently, there are three methods implemented:
The first one uses saddlepoint approximation (two variants are provided), the
second one uses importance sampling and the third one is based on the
simulation of a dual process.  This last method is not very accurate and only
given here for completeness.
}

\details{
\tabular{ll}{\cr
Package: \tab finiteruinprob\cr
Type:    \tab Package\cr
Version: \tab 0.1\cr
Date:    \tab 2014-04-11\cr
License: \tab AGPL-2.0\cr
}
~~ An overview of how to use the package, including the most important functions ~~
}

\author{Benjamin Baumgartner <benjamin@baumgrt.com>}

\references{
Gatto, R. and Baumgartner, B. (to appear, in revision)  \emph{Saddlepoint
    approximations to the probability of ruin in finite time for the compound
    Poisson risk process perturbed by diffusion}. Methodology and Computing in
    Applied Probability \bold{TBA}(TBA), pp. 1--19.
}

%~~ Optionally other standard keywords, one per line, from file KEYWORDS in
%the R documentation directory ~~
%
\keyword{ package }

\seealso{
~~ Optional links to other man pages, e.g. ~~
~~ \code{\link[<pkg>:<pkg>-package]{<pkg>}} ~~
}

%\examples{
%~~ simple examples of the most important functions ~~
%}

% vim: tw=78
