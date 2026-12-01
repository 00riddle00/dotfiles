" vim: set ft=vim tw=88 nu ai et ts=2 sw=2:
"------------------------------------------------------------------------------
" Author: 00riddle00 (Tomas Giedraitis)
" Date:   2026-12-01 16:07:46 EET
" Path:   ~/.config/obsidian/obsidian.vimrc
" URL:    https://github.com/00riddle00/dotfiles
"------------------------------------------------------------------------------

" Obsidian only looks for a vimrc file in the vault root, so symlink is needed:
"
" ln -s "${XDG_CONFIG_HOME}/obsidian/obsidian.vimrc" "${NOTES}/.obsidian.vimrc"

" ============================================================================
" General
" ============================================================================

" Keep Vim registers local unless explicitly using + or *
set clipboard=
"set clipboard=unnamed

set tabstop=4

" Override the default textwidth=0, which causes gq to fall back to 79–80
" characters. Unfortunately, this setting is reset when switching notes or
" opening new tabs. For now, manually run :tw88 when needed.
" TODO: Consider migrating to the Vim Motions plugin to resolve this issue.
set textwidth=88
exmap tw88 set textwidth=88

" ============================================================================
" Keybindings
" ============================================================================

" -------------------------------------
" Unbind default keybindings
" -------------------------------------

" Restore native Ctrl+A functionality.
" Re-sourcing the vimrc may report "No such mapping" because the mapping
" has already been removed. This error is harmless.
unmap <C-a>

" -------------------------------------
" Movement
" -------------------------------------

" Navigate by visual lines rather than logical lines
nmap j gj
nmap k gk

" -------------------------------------
" Search
" -------------------------------------

" Quickly remove search highlights
nmap <F6> :nohl<CR>

" -------------------------------------
" Tab navigation
" -------------------------------------

" Emulate native Vim gt and gT commands
" https://vimhelp.org/tabpage.txt.html#gt
exmap nextTab obcommand workspace:next-tab
exmap prevTab obcommand workspace:previous-tab
nmap gt :nextTab<CR>
nmap gT :prevTab<CR>

" -------------------------------------
" Window management
" -------------------------------------

exmap vsplit obcommand workspace:split-vertical
nmap <C-w>' :vsplit<CR>

exmap split obcommand workspace:split-horizontal
nmap <C-w>- :split<CR>

exmap focusRight obcommand editor:focus-right
nmap <C-l>  :focusRight<CR>
nmap <C-w>l :focusRight<CR>

exmap focusLeft obcommand editor:focus-left
nmap <C-h>  :focusLeft<CR>
nmap <C-w>h :focusLeft<CR>

exmap focusTop obcommand editor:focus-top
nmap <C-k>  :focusTop<CR>
nmap <C-w>k :focusTop<CR>

exmap focusBottom obcommand editor:focus-bottom
nmap <C-j>  :focusBottom<CR>
nmap <C-w>j :focusBottom<CR>

" -------------------------------------
" Note navigation
" -------------------------------------

" Navigate backward and forward through navigation history
exmap back obcommand app:go-back
exmap forward obcommand app:go-forward
nmap <C-o> :back<CR>
nmap <C-i> :forward<CR>

" -------------------------------------
" Folding
" -------------------------------------

" Emulate native Vim folding commands
exmap unfoldall obcommand editor:unfold-all
exmap togglefold obcommand editor:toggle-fold
exmap foldall obcommand editor:fold-all
exmap foldless obcommand editor:fold-less
exmap foldmore obcommand editor:fold-more

nmap zo :togglefold<CR>
nmap zc :togglefold<CR>
nmap za :togglefold<CR>
nmap zm :foldmore<CR>
nmap zM :foldall<CR>
nmap zr :foldless<CR>
nmap zR :unfoldall<CR>

" ============================================================================
" Plugins
" ============================================================================

" -------------------------------------
" Surround
" -------------------------------------

" Release the default s keybindings for surround functionality
nunmap s
vunmap s

exmap surround_wiki surround [[ ]]
exmap surround_double_quotes surround " "
exmap surround_single_quotes surround ' '
exmap surround_backticks surround ` `
exmap surround_brackets surround ( )
exmap surround_square_brackets surround [ ]
exmap surround_curly_brackets surround { }

" NOTE: Must use 'map' rather than 'nmap'.
map [[ :surround_wiki<CR>
map s" :surround_double_quotes<CR>
map s' :surround_single_quotes<CR>
map s` :surround_backticks<CR>
map sb :surround_brackets<CR>
map s( :surround_brackets<CR>
map s) :surround_brackets<CR>
map s[ :surround_square_brackets<CR>
map s] :surround_square_brackets<CR>
map s{ :surround_curly_brackets<CR>
map s} :surround_curly_brackets<CR>
