;;; org-roam.el --- org-roam configuration -*- lexical-binding: t; -*-
;;; Commentary:
;;; Configuration org-roam, set up for a Zettelkasten workflow:
;;;   journal/     fleeting notes (dailies)
;;;   concepts/    permanent notes, one idea each, in my own words
;;;   literature/  notes on books, articles, talks
;;;   entities/    people, orgs, tools, places
;;;   projects/    goal-driven work; TODOs here show in the agenda
;;; Code:

(defvar nemacs-roam-daily-head
  (concat "#+title: %<%Y-%m-%d %A>\n"
          "#+filetags: :journal:\n\n"
          "* Focus\n* Log\n* Tasks\n* Meetings\n* Review\n")
  "Header for new daily notes.  Shared by every dailies template.")

(defun nemacs-roam-dailies-goto-today ()
  "Go to today's daily note, using the log template if it must be created."
  (interactive)
  (org-roam-dailies-goto-today "d"))

(defun nemacs-roam-dailies-goto-date (&optional prefer-future)
  "Go to a daily note chosen from the calendar, without a template prompt.
Prefer past dates, unless PREFER-FUTURE is non-nil."
  (interactive "P")
  (org-roam-dailies-goto-date prefer-future "d"))

;; The Zettelkasten user manual (Info format).  Source lives in
;; info/zettelkasten.org; rebuild with "make info".
(defconst nemacs-info-directory (expand-file-name "~/elisp/info/")
  "Directory holding my local Info manuals.")

(with-eval-after-load 'info
  (add-to-list 'Info-additional-directory-list nemacs-info-directory))

(defun nemacs-zettelkasten-manual ()
  "Open the Zettelkasten user manual."
  (interactive)
  (info "(zettelkasten)"))

(bind-key "C-c n h" #'nemacs-zettelkasten-manual)

(use-package org-roam
    :ensure t
    :custom
    (org-roam-directory "~/workspace/home/org-roam/")
    (org-roam-dailies-directory "journal/")
    (org-roam-completion-everywhere t)
    ;; subtrees split out of big notes become concept notes
    (org-roam-extract-new-file-path "concepts/%<%Y%m%d%H%M%S>-${slug}.org")
    :bind   (("C-c n l"   . org-roam-buffer-toggle)
             ("C-c n f"   . org-roam-node-find)
             ("C-c n i"   . org-roam-node-insert)
             ("C-c n d"   . nemacs-roam-dailies-goto-today)
             ("C-c n >"   . org-roam-dailies-goto-next-note)
             ("C-c n <"   . org-roam-dailies-goto-previous-note)
             ("C-c n ."   . org-roam-dailies-goto-next-note)
             ("C-c n ,"   . org-roam-dailies-goto-previous-note)
             ("C-c n c"   . org-roam-dailies-capture-today)
             ("C-c n n"   . org-roam-capture)
             ("C-c n D"   . nemacs-roam-dailies-goto-date)
             ("C-c n C"   . org-roam-dailies-capture-date)
             ("C-c n t"   . org-roam-tag-add)
             ("C-c n a"   . org-roam-alias-add)
             ("C-c n r"   . org-roam-ref-add)
             ("C-c n x"   . org-roam-extract-subtree))
    :config
    (dolist (dir '("concepts" "literature" "entities" "projects"))
      (make-directory (expand-file-name dir org-roam-directory) t))

    (setq org-roam-capture-templates
          '(("c" "concept" plain "%?"
             :target (file+head "concepts/%<%Y%m%d%H%M%S>-${slug}.org"
                                "#+title: ${title}\n#+filetags: :concept:\n#+created: %U\n\n* Idea\n\n* Links\n- \n\n* Source\n")
             :unnarrowed t)
            ("l" "literature" plain "%?"
             :target (file+head "literature/%<%Y%m%d%H%M%S>-${slug}.org"
                                "#+title: ${title}\n#+filetags: :literature:\n#+created: %U\n\n* Source\n%^{Source (URL or citation)}\n\n* Summary\n\n* Key points\n\n* My thoughts\n")
             :unnarrowed t)
            ("e" "entity" plain "%?"
             :target (file+head "entities/%<%Y%m%d%H%M%S>-${slug}.org"
                                "#+title: ${title}\n#+filetags: :entity:%^{Kind|person|org|tool|place}:\n#+created: %U\n\n* Summary\n\n* Notes\n")
             :unnarrowed t)
            ("p" "project" plain "%?"
             :target (file+head "projects/%<%Y%m%d%H%M%S>-${slug}.org"
                                "#+title: ${title}\n#+filetags: :project:\n#+created: %U\n\n* Goal\n\n* Tasks\n\n* Log\n\n* Related\n\n* Outcome\n")
             :unnarrowed t)))

    (setq org-roam-dailies-capture-templates
          `(("d" "log" entry "* %<%H:%M> %?"
             :target (file+head+olp "%<%Y-%m-%d>.org" ,nemacs-roam-daily-head ("Log")))
            ("t" "task" entry "* TODO %?"
             :target (file+head+olp "%<%Y-%m-%d>.org" ,nemacs-roam-daily-head ("Tasks")))
            ("m" "meeting" entry "* %<%H:%M> %^{Meeting} %^g\n%?"
             :target (file+head+olp "%<%Y-%m-%d>.org" ,nemacs-roam-daily-head ("Meetings")))))

    ;; Show the note type (its subdirectory) in node-find.
    (cl-defmethod org-roam-node-type ((node org-roam-node))
      "Return the subdirectory of NODE's file, or empty for top-level notes."
      (let ((dir (file-name-directory
                  (file-relative-name (org-roam-node-file node) org-roam-directory))))
        (if dir (directory-file-name dir) "")))
    (setq org-roam-node-display-template
          (concat "${type:12} ${title:*} "
                  (propertize "${tags:20}" 'face 'org-tag)))

    ;; org-roam-setup is deprecated; autosync keeps the DB current.
    (org-roam-db-autosync-mode))

;;; org-roam.el ends here
