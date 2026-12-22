;;; -*- lexical-binding: t; -*-

;; Load the Emacs configuration in batch mode, and fail if it reports an error.
;; use-package shows errors as warnings, so we need to check them here.
;; Ignore errors from the byte compiler, because some packages contain
;; development files that do not compile (e.g. targets/hydra-init.el in hydra).

(defvar test-errors nil)

(advice-add 'display-warning :before
            (lambda (type message &optional level &rest _)
              (when (and (memq level '(:error :emergency))
                         (not (eq type 'bytecomp)))
                (push (format "%s: %s" type message) test-errors))))

(setq user-emacs-directory (expand-file-name "~/.config/emacs/"))
(load (locate-user-emacs-file "early-init.el") nil t)
(package-activate-all)
(load (locate-user-emacs-file "init.el") nil t)

(unless (memq 'doom-dracula custom-enabled-themes)
  (push "The theme is not enabled" test-errors))

(setq kill-emacs-hook nil)
(dolist (e test-errors)
  (message "ERROR %s" e))
(kill-emacs (if test-errors 1 0))
