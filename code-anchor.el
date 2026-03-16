;;; code-anchor.el --- Open current line in GitHub or Sourcegraph -*- lexical-binding: t; -*-

;; Author: lixuanqi
;; Version: 0.1.0
;; Package-Requires: ((emacs "28.1"))
;; Keywords: tools, vc, convenience
;; URL: https://github.com/lixuanqi/code-anchor

;;; Commentary:

;; code-anchor opens the current file location in GitHub or Sourcegraph.
;;
;; This package is intentionally small and readable so it can serve as a
;; learning project for Emacs package development.

;;; Code:

(require 'browse-url)
(require 'subr-x)

(defgroup code-anchor nil
  "Open the current location in a code hosting web UI."
  :group 'tools
  :prefix "code-anchor-")

(defcustom code-anchor-preferred-host 'github
  "Default target host used by `code-anchor-open'."
  :type '(choice (const :tag "GitHub" github)
                 (const :tag "Sourcegraph" sourcegraph))
  :group 'code-anchor)

(defcustom code-anchor-sourcegraph-base-url "https://sourcegraph.com"
  "Base URL for Sourcegraph links."
  :type 'string
  :group 'code-anchor)

(defun code-anchor--call-git (&rest args)
  "Run Git with ARGS and return trimmed stdout.
Signal an error if Git exits unsuccessfully."
  (with-temp-buffer
    (let ((status (apply #'process-file "git" nil t nil args)))
      (if (eq status 0)
          (string-trim (buffer-string))
        (error "Git failed: git %s" (string-join args " "))))))

(defun code-anchor--git-root ()
  "Return the root directory of the current Git repository."
  (let ((default-directory (or (and buffer-file-name
                                    (file-name-directory buffer-file-name))
                               default-directory)))
    (code-anchor--call-git "rev-parse" "--show-toplevel")))

(defun code-anchor--current-ref ()
  "Return the current branch name, or HEAD commit if detached."
  (let ((ref (code-anchor--call-git "rev-parse" "--abbrev-ref" "HEAD")))
    (if (string= ref "HEAD")
        (code-anchor--call-git "rev-parse" "HEAD")
      ref)))

(defun code-anchor--remote-url ()
  "Return the remote.origin.url value for the current repository."
  (let ((default-directory (code-anchor--git-root)))
    (code-anchor--call-git "config" "--get" "remote.origin.url")))

(defun code-anchor--parse-remote (remote-url)
  "Convert REMOTE-URL into a plist describing the forge host and repo."
  (cond
   ((string-match
     "\\`git@\\([^:]+\\):\\(.+?\\)\\(?:\\.git\\)?\\'"
     remote-url)
    (list :host (match-string 1 remote-url)
          :repo (match-string 2 remote-url)))
   ((string-match
     "\\`https?://\\([^/]+\\)/\\(.+?\\)\\(?:\\.git\\)?\\(?:/\\)?\\'"
     remote-url)
    (list :host (match-string 1 remote-url)
          :repo (match-string 2 remote-url)))
   (t
    (error "Unsupported remote URL: %s" remote-url))))

(defun code-anchor--file-relative-to-root ()
  "Return the current file path relative to the repository root."
  (unless buffer-file-name
    (error "Current buffer is not visiting a file"))
  (file-relative-name buffer-file-name (code-anchor--git-root)))

(defun code-anchor--line-range ()
  "Return the current line range as a cons cell `(START . END)'."
  (if (use-region-p)
      (let ((start (line-number-at-pos (region-beginning)))
            (end (line-number-at-pos (max (region-beginning)
                                          (1- (region-end))))))
        (cons start end))
    (let ((line (line-number-at-pos (point))))
      (cons line line))))

(defun code-anchor--github-url (remote file ref start-line end-line)
  "Build a GitHub URL from REMOTE, FILE, REF, START-LINE and END-LINE."
  (let* ((data (code-anchor--parse-remote remote))
         (host (plist-get data :host))
         (repo (plist-get data :repo))
         (fragment
          (if (= start-line end-line)
              (format "#L%d" start-line)
            (format "#L%d-L%d" start-line end-line))))
    (format "https://%s/%s/blob/%s/%s%s"
            host repo ref file fragment)))

(defun code-anchor--sourcegraph-url (remote file ref start-line end-line)
  "Build a Sourcegraph URL from REMOTE, FILE, REF, START-LINE and END-LINE."
  (let* ((data (code-anchor--parse-remote remote))
         (repo (plist-get data :repo))
         (base (string-remove-suffix "/" code-anchor-sourcegraph-base-url)))
    (format "%s/%s@%s/-/blob/%s?L%d-%d"
            base repo ref file start-line end-line)))

(defun code-anchor--url-for (target)
  "Return a URL for TARGET using the current buffer location."
  (let* ((remote (code-anchor--remote-url))
         (ref (code-anchor--current-ref))
         (file (code-anchor--file-relative-to-root))
         (range (code-anchor--line-range))
         (start (car range))
         (end (cdr range)))
    (pcase target
      ('github
       (code-anchor--github-url remote file ref start end))
      ('sourcegraph
       (code-anchor--sourcegraph-url remote file ref start end))
      (_
       (error "Unsupported target: %s" target)))))

(defun code-anchor-open ()
  "Open the current line or active line range using `code-anchor-preferred-host'."
  (interactive)
  (browse-url (code-anchor--url-for code-anchor-preferred-host)))

(defun code-anchor-open-github ()
  "Open the current line or active line range on GitHub."
  (interactive)
  (browse-url (code-anchor--url-for 'github)))

(defun code-anchor-open-sourcegraph ()
  "Open the current line or active line range on Sourcegraph."
  (interactive)
  (browse-url (code-anchor--url-for 'sourcegraph)))

(provide 'code-anchor)

;;; code-anchor.el ends here
