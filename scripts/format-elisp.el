;;; format-elisp.el --- Format Emacs Lisp files -*- lexical-binding: t -*-

;; Usage: emacs -Q --batch --load scripts/format-elisp.el [check] FILE...
;;
;; With "check", list the files that are not formatted and exit with status 1.

(let ((check (equal (car command-line-args-left) "check"))
      (inhibit-message t)
      (failed nil))
  (when check
    (pop command-line-args-left))
  (while command-line-args-left
    (let ((file (pop command-line-args-left)))
      (with-temp-buffer
        (insert-file-contents file)
        (let ((before (buffer-string)))
          (delay-mode-hooks (emacs-lisp-mode))
          (setq indent-tabs-mode nil)
          (indent-region (point-min) (point-max))
          (delete-trailing-whitespace)
          (unless (string= before (buffer-substring-no-properties (point-min) (point-max)))
            (if check
                (progn
                  (setq failed t)
                  (princ (format "Not formatted: %s\n" file) #'external-debugging-output))
              (write-region nil nil file)))))))
  (kill-emacs (if failed 1 0)))
