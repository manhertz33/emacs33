;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-
(load! "secrets")
;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!
;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")
;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!
;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 14)
      doom-variable-pitch-font (font-spec :family "JetBrainsMonoNL Nerd Font" :size 15))

(setq doom-theme 'doom-gruvbox)
(setq make-pointer-invisible nil)
;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)
;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")
;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:


;; --- Global Display Line Numbers ---
(global-display-line-numbers-mode t)

;; --- Org Capture Templates ---
(after! org
  (setq org-capture-templates
        '(("i" "Inbox" entry (file "~/org/inbox.org")
           "* %?\n:PROPERTIES:\n:CREATED: %U\n:END:\n")
          ("s" "Study Notes" plain
           (file (lambda ()
                   (let* ((title (read-string "Title: "))
                          (slug (downcase (replace-regexp-in-string "[^a-z0-9]+" "-" title)))
                          (fname (format "~/org/study/%s-%s.org"
                                        (format-time-string "%Y-%m-%d") slug)))
                     (make-directory (expand-file-name "~/org/study/") t)
                     (expand-file-name fname))))
           (file "~/org/templates/study-notes.org")
           :immediate-finish nil)
          ("p" "Philosophy Reflection" plain
           (file (lambda ()
                   (make-directory (expand-file-name "~/org-roam-files/philosophy/") t)
                   (expand-file-name (format "~/org-roam-files/philosophy/%s-philosophy-reflection.org"
                                             (format-time-string "%Y-%m-%d")))))
           "#+title: Philosophy Reflection - %<%Y-%m-%d>\n#+date: %<%Y-%m-%d>\n#+filetags: :philosophy:reflection:\n\n* Question to sit with\n%?\n\n* Thought to dissolve\n\n* Greene's Mastery insight\n\n* Consciousness prompt\n\n* Shadow truth\n\n* My reflections\n"
           :immediate-finish nil
           :jump-to-captured t))))

;; --- empv (media player) ---
(use-package! empv
  :config
  (setq empv-mpv-binary "mpv"))

;; --- Journal with calendar navigation ---
(defun my/open-journal ()
  "Open journal.org and jump to a date via calendar picker (default: today)."
  (interactive)
  (find-file (expand-file-name "~/org/journal.org"))
  (let* ((date (org-read-date nil nil nil "Jump to date: "))
         (pattern (substring date 0 10)))
    (goto-char (point-min))
    (if (re-search-forward (concat "^\\* " (regexp-quote pattern)) nil t)
        (progn (org-show-entry) (org-show-subtree) (recenter))
      (message "No entry found for %s" pattern))))

(map! :leader
      :desc "Fight Club" "o 1" (lambda () (interactive)
                                 (start-process "mpv-fightclub" nil "mpv" (expand-file-name "~/Videos/fight-club.mp4")))
      :desc "Dispenza Meditation" "o 2" (lambda () (interactive)
                                 (start-process "mpv-meditation" nil "mpv" (expand-file-name "~/Videos/meditations/dispenza-placebo.webm")))
      :desc "Stop Media" "o 0" (lambda () (interactive)
                                 (shell-command "pkill mpv"))
      :desc "Philosophy" "o 3" (lambda () (interactive)
                                 (find-file (expand-file-name "~/org/philosophy.org"))
                                 (let* ((date (org-read-date nil nil nil "Jump to date: "))
                                        (pattern (substring date 0 10)))
                                   (goto-char (point-min))
                                   (if (re-search-forward (concat "^\\* " (regexp-quote pattern)) nil t)
                                       (progn (org-show-entry) (org-show-subtree) (recenter))
                                     (message "No entry found for %s" pattern))))
      :desc "Journal" "o 4" (lambda () (interactive)
                                 (find-file (expand-file-name "~/org/journal.org"))
                                 (let* ((date (org-read-date nil nil nil "Jump to date: "))
                                        (pattern (substring date 0 10)))
                                   (goto-char (point-min))
                                   (if (re-search-forward (concat "^\\* " (regexp-quote pattern)) nil t)
                                       (progn (org-show-entry) (org-show-subtree) (recenter))
                                     (message "No entry found for %s" pattern)))))

;; --- Agent Shell ---
(use-package! agent-shell
  :config
  (setq agent-shell-google-key my/gemini-key))

(map! :leader
      :desc "Agent Shell" "o A" #'agent-shell)

;; --- Mixed Pitch (proportional font in org) ---
(add-hook! 'org-mode-hook #'mixed-pitch-mode)

;; --- Olivetti (centered writing) ---
(use-package! olivetti
  :config
  (setq olivetti-body-width 88)
  (add-hook! '(org-mode-hook markdown-mode-hook) #'olivetti-mode))

(map! :leader
      :desc "Toggle olivetti" "t o" #'olivetti-mode)

;; --- Nov.el (epub reader) ---
(use-package! nov
  :mode ("\\.epub\\'" . nov-mode)
  :config
  (setq nov-text-width 80
        nov-save-place-file (expand-file-name "nov-places" doom-cache-dir)))

;; --- Ebook Library ---
(defun open-ebook-library ()
  "Browse the ebook library at ~/books."
  (interactive)
  (find-file (expand-file-name "~/books/")))

(map! :leader
      :desc "Ebook library" "o b" #'open-ebook-library)

;; --- Org-noter (annotate PDFs/epubs with org notes) ---
(use-package! org-noter
  :config
  (setq org-noter-notes-window-location 'horizontal-split
        org-noter-always-create-frame nil
        org-noter-notes-search-path '("~/org-roam-files/")
        org-noter-default-notes-file-names '("notes.org")))

;; --- Org-drill (spaced repetition flashcards) ---
(use-package! org-drill
  :config
  (setq org-drill-add-random-noise-to-intervals-p t
        org-drill-learn-fraction 0.4))

;; --- WSL2 browser fix ---
(defun wsl-browse-url (url &optional _new-window)
  "Open URL in Windows browser from WSL2."
  (shell-command (concat "cmd.exe /c start \"\" " (shell-quote-argument url))))

(setq browse-url-browser-function #'wsl-browse-url)

;; --- Org Roam UI (3D graph) ---
(use-package! org-roam-ui
  :after org-roam
  :config
  (setq org-roam-ui-sync-theme t
        org-roam-ui-follow t
        org-roam-ui-update-on-save t
        org-roam-ui-open-on-start nil))

(defun open-roam-ui-in-emacs ()
  "Open org-roam-ui graph inside Emacs using xwidget-webkit."
  (interactive)
  (org-roam-ui-mode +1)
  (run-with-timer 1 nil (lambda ()
                          (xwidget-webkit-browse-url "http://localhost:35901"))))

(map! :leader
      :desc "Org Roam Graph" "n r u" #'open-roam-ui-in-emacs
      :desc "Org Roam Insert Node" "n r 1" #'org-roam-node-insert)

;; --- Org Roam Dailies (Journal) ---
(after! org-roam
  (setq org-roam-dailies-directory "~/org-roam-files/daily/")
  (setq org-roam-dailies-capture-templates
        '(("d" "daily" entry
           "* %?"
           :target (file+head "%<%Y-%m-%d>.org"
                              "#+title: %<%A, %B %d %Y>
#+date: %<%Y-%m-%d>

* Morning
** Focus for today
-

* Notes

* Evening
** What went well
-
** What to carry forward
- ")))))


(use-package! kkp
  :config
  (global-kkp-mode +1))

(setq xterm-extra-capabilities '(t))

;; --- Claude Code in vterm ---
(defun open-claude-code ()
  "Open vterm and run claude in the current directory."
  (interactive)
  (let ((default-directory (or (and buffer-file-name (file-name-directory buffer-file-name))
                               default-directory)))
    (vterm (generate-new-buffer-name "*claude*"))
    (run-with-timer 0.5 nil (lambda ()
                              (vterm-send-string "/home/ori28/.local/bin/claude\n")))))

(map! :leader
      :desc "Claude Code" "o c" #'open-claude-code)

;; --- YT Study (video note-taking) ---
(use-package! org-media-note
  :hook (org-mode . org-media-note-mode)
  :config
  (setq org-media-note-screenshot-image-dir
        (expand-file-name "~/org-roam-files/media/screenshots/")))

(defun my/yt-study-open ()
  "Browse and open an existing YT study node."
  (interactive)
  (org-roam-node-find nil nil
                      (lambda (node)
                        (member "study" (org-roam-node-tags node)))))

(defun my/yt-study-dispatch ()
  "Open existing study or create a new one."
  (interactive)
  (if (y-or-n-p "Open existing study? ")
      (my/yt-study-open)
    (call-interactively #'my/yt-study)))

(defun my/yt-study (url)
  "Open a video for study and create a structured org-roam node."
  (interactive "sVideo URL or file path: ")
  (let* ((title (read-string "Study title: "))
         (id (org-id-new))
         (fname (expand-file-name
                 (format "study-%s.org" (format-time-string "%Y%m%d%H%M%S"))
                 (expand-file-name "~/org-roam-files/"))))
    (find-file fname)
    (insert (format ":PROPERTIES:\n:ID:       %s\n:END:\n" id))
    (insert (format "#+title: Study: %s\n" title))
    (insert (format "#+date: %s\n" (format-time-string "%Y-%m-%d")))
    (insert "#+filetags: :study:video:\n")
    (insert "#+TODO: POINT | DONE\n\n")
    (insert (format "* Source\n[[%s][Watch Video]]\n\n" url))
    (insert "* ─────────────────────────────────────\n")
    (insert "* MAIN POINTS                                               :points:\n")
    (insert "* ─────────────────────────────────────\n\n")
    (insert "** \n\n")
    (insert "* ─────────────────────────────────────\n")
    (insert "* TIMESTAMPS                                            :timestamps:\n")
    (insert "* ─────────────────────────────────────\n")
    (insert "#+begin_quote\n")
    (insert "While watching: press C-c m a to insert a timestamped note.\n")
    (insert "Click any timestamp to jump back to that moment.\n")
    (insert "#+end_quote\n\n")
    (insert "* ─────────────────────────────────────\n")
    (insert "* QUESTIONS                                              :questions:\n")
    (insert "* ─────────────────────────────────────\n\n")
    (insert "** \n\n")
    (insert "* ─────────────────────────────────────\n")
    (insert "* INSIGHTS & CONNECTIONS                                  :insights:\n")
    (insert "* ─────────────────────────────────────\n\n")
    (insert "** \n\n")
    (insert "* ─────────────────────────────────────\n")
    (insert "* ACTION ITEMS                                             :actions:\n")
    (insert "* ─────────────────────────────────────\n\n")
    (insert "- [ ] \n\n")
    (insert "* ─────────────────────────────────────\n")
    (insert "* SUMMARY                                                 :summary:\n")
    (insert "* ─────────────────────────────────────\n\n")
    (insert "* ─────────────────────────────────────\n")
    (insert "* AI CHAT                                                  :aichat:\n")
    (insert "* ─────────────────────────────────────\n\n")
    (insert "[[elisp:(my/yt-study-chat)][+ New AI Chat →]]\n\n")
    (save-buffer)
    (when (fboundp 'org-roam-db-update-file)
      (org-roam-db-update-file fname))
    (mpv-play url)))

(defun my/yt-study-chat ()
  "Create a linked gptel org-roam node from the current study buffer."
  (interactive)
  (let* ((study-id (save-excursion (goto-char (point-min)) (org-id-get)))
         (study-title (or (cadr (assoc "TITLE" (org-collect-keywords '("TITLE"))))
                          (buffer-name)))
         (chat-id (org-id-new))
         (chat-title (format "Chat — %s  %s" study-title (format-time-string "%m/%d %H:%M")))
         (chat-fname (expand-file-name
                      (format "ai-chat-%s.org" (format-time-string "%Y%m%d%H%M%S"))
                      (expand-file-name "~/org-roam-files/"))))
    ;; Add a named link in the study buffer's AI CHAT section
    (save-excursion
      (when (re-search-forward "^\\* AI CHAT" nil t)
        (forward-line 2)
        (insert (format "- [[id:%s][%s]]\n" chat-id chat-title))))
    (save-buffer)
    ;; Create the chat node with backlink
    (find-file chat-fname)
    (insert (format ":PROPERTIES:\n:ID:       %s\n:END:\n" chat-id))
    (insert (format "#+title: %s\n" chat-title))
    (insert (format "#+date: %s\n" (format-time-string "%Y-%m-%d")))
    (insert "#+filetags: :ai:study:\n\n")
    (insert (format "[[id:%s][← %s]]\n\n" study-id study-title))
    (save-buffer)
    (org-roam-db-update-file chat-fname)
    ;; Start gptel in this node
    (gptel-mode +1)
    (goto-char (point-max))))

(after! org-media-note
  (map! :map org-mode-map
        :localleader
        :prefix ("m" . "media")
        "p" #'org-media-note-hydra/body
        "a" #'org-media-note-insert-link
        "s" #'org-media-note-insert-screenshot
        "t" #'org-media-note-toggle-timestamp-pattern
        "q" #'my/yt-study-chat))

(map! :leader
      :desc "YT Study" "o y" #'my/yt-study-dispatch)

;; --- Ghostty terminal ---
(defun open-ghostty-here ()
  "Open Ghostty in the current file's directory."
  (interactive)
  (let ((dir (or (and buffer-file-name (file-name-directory buffer-file-name))
                 default-directory)))
    (start-process "ghostty" nil "ghostty" (concat "--working-directory=" dir))))

(map! :leader
      :desc "Open Ghostty here" "o G" #'open-ghostty-here)

;; --- Spell suggestions & diction ---
;; Add ispell completions via cape in text modes (inline suggestions via corfu)
(add-hook! '(org-mode-hook markdown-mode-hook text-mode-hook)
  (defun my/add-cape-ispell ()
    (add-to-list 'completion-at-point-functions #'cape-ispell t)))

;; writegood-mode: highlights passive voice, weasel words, weak diction
(use-package! writegood-mode
  :hook ((org-mode markdown-mode text-mode) . writegood-mode))

(map! :leader
      :desc "Toggle writegood" "t W" #'writegood-mode)

;; --- gptel (LLM chat) ---
(use-package! gptel
  :config
  (gptel-make-gemini "Gemini" :stream t :key my/gemini-key)
  (setq gptel-backend (gptel-make-anthropic "Claude"
                        :stream t
                        :key my/anthropic-key)
        gptel-model 'claude-sonnet-4-6
        gptel-default-mode 'org-mode)

  (defun my/gptel-save-to-roam ()
    "On first AI response, save gptel buffer as an org-roam node."
    (when (and (derived-mode-p 'org-mode)
               (not buffer-file-name))
      (let* ((title (format "AI Chat %s" (format-time-string "%Y-%m-%d %H:%M")))
             (id (org-id-new))
             (fname (expand-file-name
                     (format "ai-chat-%s.org" (format-time-string "%Y%m%d%H%M%S"))
                     (expand-file-name "~/org-roam-files/"))))
        (set-visited-file-name fname)
        (save-excursion
          (goto-char (point-min))
          (insert (format ":PROPERTIES:\n:ID:       %s\n:END:\n#+title: %s\n#+filetags: :ai:gptel:\n\n" id title)))
        (save-buffer)
        (when (fboundp 'org-roam-db-update-file)
          (org-roam-db-update-file fname)))))

  (add-hook 'gptel-post-response-hook #'my/gptel-save-to-roam)

  ;; Right-click context menu: send selection to gptel
  (defun my/gptel-send-region-menu ()
    "Send selected region to gptel (for use in context menus)."
    (interactive)
    (if (use-region-p)
        (gptel-send (region-beginning) (region-end))
      (gptel-send)))

  (add-hook 'context-menu-functions
            (lambda (menu click)
              (when (use-region-p)
                (define-key-after menu [gptel-separator] menu-bar-separator)
                (define-key-after menu [gptel-send]
                  '(menu-item "Send to gptel" my/gptel-send-region-menu)))
              menu))

  (map! :leader
        :desc "gptel chat" "o g" #'gptel
        :desc "gptel send" "o s" #'gptel-send))
