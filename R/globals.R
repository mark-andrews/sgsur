# Functions from base packages other than base, imported individually so
# that they do not mask the dplyr functions of the same names, such as
# filter() and lag().

#' @importFrom stats binom.test dbeta dbinom dhyper ecdf integrate
#' @importFrom stats model.frame optimize pnorm pt qbeta qnorm qt rbinom
#' @importFrom stats residuals.lm rhyper sd uniroot
#' @importFrom utils install.packages installed.packages
#' @importFrom rlang :=
NULL

# Column names used unquoted in dplyr, tidyr and ggplot2 code, which
# R CMD check would otherwise report as undefined global variables.
utils::globalVariables(c(
  ".bin", ".cooksd", ".fitted", ".hat", ".resid", ".rowname", ".std.resid",
  "CI_high", "CI_low", "R2", "adj.r.squared", "adjusted R2", "as_extreme",
  "as_or_more_extreme", "bin_count", "cor", "delta", "density", "df",
  "df.residual", "estimate", "gp", "label", "lower", "more_extreme", "name",
  "p", "p.value", "r.squared", "stars", "statistic", "term", "upper",
  "value", "var1", "var2", "x", "y", "z"
))
