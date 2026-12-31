" Lampkeeper Vim settings (self-contained)
set nocompatible
syntax on
filetype plugin indent on

set number
set encoding=utf-8
set tabstop=4
set shiftwidth=4
set expandtab

" Color scheme
set background=dark
colorscheme murphy

" Assembler dialect
let g:asmsyntax = 'a65'

" GUI settings
if has('gui_running')
  set guifont=Consolas:h11
endif

" Windows terminal redraw fix
if !has('gui_running')
  set t_ut=
endif

" C/C++ auto-format on save with clang-format (safe)
function! FormatCOnSave()
  if !executable('clang-format')
    return
  endif
  let l:pos = getpos('.')
  let l:tmp = expand('%:p:h') . '/._clangfmt_tmp.' . expand('%:e')
  call writefile(getline(1, '$'), l:tmp)
  call system('clang-format -style=file -i ' . shellescape(l:tmp))
  if v:shell_error == 0
    let l:out = readfile(l:tmp)
    if len(l:out) > 0
      %delete _
      call setline(1, l:out)
      call setpos('.', l:pos)
    endif
  endif
  call delete(l:tmp)
endfunction
autocmd BufWritePre *.c,*.h call FormatCOnSave()

" Python auto-format on save with black (safe)
function! FormatPythonOnSave()
  let l:black = 'black'
  if !executable(l:black)
    return
  endif
  let l:pos = getpos('.')
  let l:tmp = tempname() . '.py'
  call writefile(getline(1, '$'), l:tmp)
  call system(l:black . ' -q ' . shellescape(l:tmp))
  if v:shell_error == 0
    let l:out = readfile(l:tmp)
    if len(l:out) > 0
      %delete _
      call setline(1, l:out)
      call setpos('.', l:pos)
    endif
  endif
  call delete(l:tmp)
endfunction
autocmd BufWritePre *.py call FormatPythonOnSave()

" Build with :make and jump through errors with :cn and :cp
set makeprg=pwsh\ -NoProfile\ -File\ build.ps1
set errorformat=%f:%l:\ %trror:\ %m,%f:%l:\ %tarning:\ %m
set errorformat+=%f(%l):\ %trror:\ %m,%f(%l):\ %tarning:\ %m
set errorformat+=%f\ (%l):\ %trror:\ %m
