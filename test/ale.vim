" Checks the ALE linter against the real language server. Run with test/run.sh.
let &runtimepath = getcwd() . ',' . $ALE_PATH . ',' . $VIMRUNTIME
filetype plugin on
syntax on
runtime plugin/ale.vim

let s:dir = resolve(tempname())
call mkdir(s:dir . '/repo/.git', 'p')
call mkdir(s:dir . '/repo/book/config', 'p')
call mkdir(s:dir . '/repo/book/soups', 'p')
call mkdir(s:dir . '/repo/other', 'p')
call mkdir(s:dir . '/loose', 'p')
call writefile([], s:dir . '/repo/book/config/aisle.conf')
runtime ale_linters/cook/cook.vim

for [s:file, s:root] in [['repo/book/soups/a.cook', 'repo/book'], ['repo/other/b.cook', 'repo'], ['loose/c.cook', 'loose']]
  execute 'edit' fnameescape(s:dir . '/' . s:file)
  call assert_equal(s:dir . '/' . s:root, ale_linters#cook#cook#GetProjectRoot(bufnr('')), s:file)
endfor

" An error is reported, and goes away once it is fixed.
function! s:WaitFor(count) abort
  for l:i in range(100)
    if len(ale#engine#GetLoclist(bufnr(''))) == a:count
      return
    endif
    sleep 100m
  endfor
endfunction

if executable('cook')
  execute 'edit' fnameescape(s:dir . '/repo/book/soups/d.cook')
  call setline(1, ['Add @salt.', '', 'Wait ~{} now.'])
  silent write
  ALELint
  call s:WaitFor(1)
  let s:found = ale#engine#GetLoclist(bufnr(''))
  call assert_equal([[3, 'E', 'cook']], map(copy(s:found), '[v:val.lnum, v:val.type, v:val.linter_name]'))
  call setline(3, 'Wait now.')
  silent write
  ALELint
  call s:WaitFor(0)
  call assert_equal([], ale#engine#GetLoclist(bufnr('')))
endif

ALEStopAllLSPs
call delete(s:dir, 'rf')

if empty(v:errors)
  call writefile(['ALE checks passed' . (executable('cook') ? '' : ' (cook not found: server not tested)')], '/dev/stdout', 'a')
  qall!
endif
call writefile(v:errors, '/dev/stdout', 'a')
cquit
