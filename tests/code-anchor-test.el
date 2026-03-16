;;; code-anchor-test.el --- Tests for code-anchor -*- lexical-binding: t; -*-

;;; Commentary:

;; These tests focus on pure URL-building behavior so they stay fast and easy
;; to understand while the package is still small.

;;; Code:

(add-to-list 'load-path default-directory)
(require 'ert)
(require 'code-anchor)

(ert-deftest code-anchor-parse-github-ssh-remote ()
  (should
   (equal
    (code-anchor--parse-remote "git@github.com:owner/repo.git")
    '(:host "github.com" :repo "owner/repo"))))

(ert-deftest code-anchor-parse-github-https-remote ()
  (should
   (equal
    (code-anchor--parse-remote "https://github.com/owner/repo.git")
    '(:host "github.com" :repo "owner/repo"))))

(ert-deftest code-anchor-builds-single-line-github-url ()
  (should
   (equal
    (code-anchor--github-url
     "git@github.com:owner/repo.git"
     "code-anchor.el"
     "main"
     12
     12)
    "https://github.com/owner/repo/blob/main/code-anchor.el#L12")))

(ert-deftest code-anchor-builds-range-github-url ()
  (should
   (equal
    (code-anchor--github-url
     "https://github.com/owner/repo.git"
     "lib/example.el"
     "feature/branch"
     10
     14)
    "https://github.com/owner/repo/blob/feature/branch/lib/example.el#L10-L14")))

(ert-deftest code-anchor-builds-sourcegraph-url ()
  (let ((code-anchor-sourcegraph-base-url "https://sourcegraph.example.com"))
    (should
     (equal
      (code-anchor--sourcegraph-url
       "git@github.com:owner/repo.git"
       "lib/example.el"
       "main"
       20
       20)
      "https://sourcegraph.example.com/owner/repo@main/-/blob/lib/example.el?L20-20"))))

(provide 'code-anchor-test)

;;; code-anchor-test.el ends here
