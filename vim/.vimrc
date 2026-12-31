" Basic stuff
set number			 					" Show line numbers
set cursorline						" Highlight current line

" Indentation & Tabs
set noexpandtab						" Use real tabs, not spaces 
set tabstop=2
set shiftwidth=2
set smartindent						" Autoindent new lines

" Search behaviour
set ignorecase 						" Case-insenstive search...
set smartcase 						" ...unlles you type capital letters
set hlsearch							" Highlight matches

" Quality of Life
set clipboard=unnamedplus " Use system clipboard
"set mouse=a								" Enable mouse support
set wrap 									" Line wrapping on
set laststatus=2
set noerrorbells  				" Do not use beep error
set visualbell						" Flash screen on error
set backspace=indent,eol,start

" Appearance
syntax on 								" Enable syntax highlighting

" Performance
set updatetime=300				" Faster updates for plugins or linting

" =======================================
" 1. START of the vim-plug section
" =======================================
" Install vim-plug and plugins on first run (needs curl)
if empty(glob('~/.vim/autoload/plug.vim'))
  silent !curl -fLo ~/.vim/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

call plug#begin('~/.vim/plugged')

Plug 'rakr/vim-one'
"Plug 'catppuccin/vim', { 'as': 'catppuccin' }
"Plug 'altercation/vim-colors-solarized'
"Plug 'morhetz/gruvbox'


call plug#end()

" themes & colors

if $TERM ==# 'linux'
    " Pure console: limited colors
    set notermguicolors
    set t_Co=16
    set mouse=a             " Mouse through gpm (hold Shift to select text)
    colorscheme desert
else
    " Terminal emulator
    if has("termguicolors")
        set termguicolors
    endif
		set background=light
		silent! colorscheme one   " missing until vim-plug installs it
endif
