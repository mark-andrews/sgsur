# car and lme4 both define an S3 method na.action.merMod, and whichever of
# them is loaded second overwrites the other's and prints a note, which
# would appear every time sgsur is loaded. car, afex and lmerTest, which
# between them load car and lme4, are therefore not imported but loaded
# here, with the note switched off by the environment variable that R
# provides for the purpose.
.onLoad <- function(libname, pkgname) {
  var <- "_R_S3_METHOD_REGISTRATION_NOTE_OVERWRITES_"
  old <- Sys.getenv(var, unset = NA)
  do.call(Sys.setenv, stats::setNames(list("false"), var))
  on.exit(
    if (is.na(old)) Sys.unsetenv(var) else do.call(Sys.setenv, stats::setNames(list(old), var))
  )
  loadNamespace("car")
  loadNamespace("afex")
  loadNamespace("lmerTest")
  invisible()
}

# Call the function `fun` in place of the function that called this one,
# with the same arguments, in the caller's environment. The model objects
# returned then record the call as written, so that update() and similar
# functions that re-evaluate it still work.
forward_call <- function(fun) {
  call <- sys.call(-1)
  call[[1]] <- fun
  eval(call, parent.frame(2))
}

#' Functions from car, afex and lmerTest
#'
#' `leveneTest()` from the car package, `aov_car()` and `nice()` from the
#' afex package, and `lmer()` from the lmerTest package, made available by
#' sgsur under their usual names.
#' Each passes its arguments to the function of the same name in its
#' package, whose documentation describes it: [car::leveneTest()],
#' [afex::aov_car()], [afex::nice()] and [lmerTest::lmer()].
#'
#' They are defined here rather than re-exported, as the functions of other
#' packages are, so that car and lme4 can be loaded without the note that
#' they would otherwise print when sgsur is loaded.
#'
#' @param ... Arguments passed to the function in car, afex or lmerTest.
#'
#' @return The value of the function in car, afex or lmerTest.
#'
#' @name car-afex-lmerTest
NULL

#' @rdname car-afex-lmerTest
#' @export
leveneTest <- function(...) forward_call(quote(car::leveneTest))

#' @rdname car-afex-lmerTest
#' @export
aov_car <- function(...) forward_call(quote(afex::aov_car))

#' @rdname car-afex-lmerTest
#' @export
nice <- function(...) forward_call(quote(afex::nice))

#' @rdname car-afex-lmerTest
#' @export
lmer <- function(...) forward_call(quote(lmerTest::lmer))
