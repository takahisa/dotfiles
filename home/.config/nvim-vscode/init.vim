" Do not create swap, undo, and backup files.
set nobackup
set noswapfile
set noundofile

" Do not create .viminfo"
set viminfo=

" Key bindings
let mapleader = "\<Space>"
nnoremap <Leader>r <Cmd>source $MYVIMRC <CR>

nnoremap <Leader>e <Cmd>lua require('vscode').action('workbench.action.quickOpen')<CR>

nnoremap [b <Cmd>lua require('vscode').action('workbench.action.previousEditor')<CR>
nnoremap ]b <Cmd>lua require('vscode').action('workbench.action.nextEditor')<CR>

nnoremap <Esc><Esc> :nohlsearch<CR>
