#' Install the packages listed in sgsur's *Suggests*
#'
#' The core functionality of sgsur works after you install the package
#' itself and any packages in its *Imports* field.
#' However, throughout the accompanying textbook, we will use some packages
#' that are not *Imports* dependencies.
#' These are not required for sgsur code to work, but are used or are recommended
#' in the book.
#' This function installs all these extra packages.
#'
#' `install_extras()` checks which of those suggested packages are not
#' currently installed and installs just the missing ones.  Dependencies of
#' each extra package (their own *Depends*, *Imports*, and *LinkingTo*)
#' are handled automatically by \code{\link[utils]{install.packages}}.
#'
#' The function never installs packages silently: it prints the list of names
#' it is about to install, or a friendly message if everything is already
#' present.
#'
#' @return Called for its side effect of installing packages; invisibly returns
#'   the character vector of packages that were requested for installation.
#'
#' @examples
#' # Installs packages, so it is run only when called interactively
#' if (interactive()) {
#'   install_extras()
#' }
#'
#' @seealso \code{\link[utils]{install.packages}},
#'   \code{\link{installed.packages}}
#' @export
install_extras <- function() {
  extras <- setdiff(
    tools::package_dependencies(
      "sgsur",
      which = "Suggests", # look only at Suggests
      db = installed.packages(),
      recursive = FALSE # do not chase their own Suggests
    )$sgsur,
    rownames(installed.packages())
  )

  if (length(extras)) {
    message("Installing: ", paste(extras, collapse = ", "))
    install.packages(extras)
  } else {
    message("All suggested packages are already installed.")
  }

  invisible(extras)
}


#' Copy a file from *inst/extdata* into a directory
#'
#' This helper lets users experiment with the small demo files that ship
#' with **sgsur** without asking them to locate the
#' installation directory.  It looks for `filename` inside the package's
#' *inst/extdata* folder, checks a few safety conditions, then copies the
#' file to `dir`.
#'
#' If `dir` is not given, the file is copied to the working directory, but
#' only in an interactive session and only after the user confirms.  In a
#' non-interactive session, such as a script run with `Rscript` or a
#' document being rendered, `dir` must be given, and `dir = "."` copies the
#' file to the working directory without asking.
#'
#' The call aborts with an informative error when
#' * the requested file is not present in *extdata*,
#' * `dir` is not given in a non-interactive session,
#' * `dir` is not an existing directory, or
#' * a file of the same name already exists in `dir` and
#'   `overwrite = FALSE`.
#'
#' @param filename A single character string giving the exact path to the
#'   resource within *inst/extdata*.  Sub-directories are allowed, e.g.
#'   `"csv/demo.csv"` or `"images/logo.png"`.
#' @param dir The directory to copy the file into.  If missing, the working
#'   directory is used after the user confirms, in interactive sessions only.
#' @param overwrite Should an existing target file be replaced?  Defaults to
#'   `FALSE`, in which case the function stops rather than overwrite data.
#'
#' @return Invisibly returns a logical scalar: `TRUE` when the copy succeeded
#'   and `FALSE` otherwise, including when the user declines to copy.  The
#'   function is called for its side effect of writing a file; on success it
#'   prints a short message, on failure it raises an error or warning.
#'
#' @section See also:
#' * [system.file()] for locating files inside installed packages.
#' * [base::file.copy()] which does the low-level transfer.
#'
#' @examples
#' ## copy the example CSV that ships with the package -----------------
#' tmp <- tempdir()
#' copy_extdata("screensurvey.csv", dir = tmp)
#' head(read.csv(file.path(tmp, "screensurvey.csv"))) # inspect its contents
#'
#' ## overwrite protection --------------------------------------------
#' # copy_extdata("screensurvey.csv", dir = tmp) would now stop with an error
#' copy_extdata("screensurvey.csv", dir = tmp, overwrite = TRUE) # replace it
#'
#' unlink(file.path(tmp, "screensurvey.csv")) # clean up
#'
#' @export
copy_extdata <- function(filename, dir, overwrite = FALSE) {
  # Get the current package name automatically
  pkg_name <- utils::packageName()

  # Find the source file in extdata
  source_file <- system.file("extdata", filename, package = pkg_name)

  # Check if file exists
  if (source_file == "" || !file.exists(source_file)) {
    stop("File '", filename, "' not found in package extdata")
  }

  # Without dir, copy to the working directory only with the user's consent
  if (missing(dir)) {
    if (!is_interactive()) {
      stop("Give the directory to copy '", filename, "' into, such as ",
           "dir = \".\" for the working directory.")
    }
    dir <- getwd()
    if (!isTRUE(confirm_copy(filename, dir))) {
      message("File '", filename, "' was not copied.")
      return(invisible(FALSE))
    }
  }

  if (!dir.exists(dir)) {
    stop("Directory '", dir, "' does not exist.")
  }

  # Get destination path
  dest_file <- file.path(normalizePath(dir), filename)

  # Check if destination exists and overwrite is FALSE
  if (file.exists(dest_file) && !overwrite) {
    stop("File '", filename, "' already exists. Use overwrite = TRUE to replace it.")
  }

  # Copy to the destination directory
  success <- file.copy(source_file, dest_file, overwrite = overwrite)

  if (success) {
    message("File '", filename, "' copied to: ", dest_file)
  } else {
    warning("Failed to copy file '", filename, "'")
  }

  return(invisible(success))
}

# Wrappers for interactive() and utils::askYesNo(), so that tests can
# replace them.
is_interactive <- function() interactive()

confirm_copy <- function(filename, dir) {
  utils::askYesNo(paste0("Copy '", filename, "' to ", dir, "?"))
}
