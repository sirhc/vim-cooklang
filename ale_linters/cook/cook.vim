" Description: Cooklang language server, built into the cook command
" (https://github.com/cooklang/cookcli)

call ale#Set('cook_cook_executable', 'cook')

" The recipe collection, which references like @./sauces/Hollandaise{} start
" from: the nearest directory with CookCLI settings, then the git repository,
" then the recipe's own directory.
function! ale_linters#cook#cook#GetProjectRoot(buffer) abort
  for l:name in ['aisle.conf', 'pantry.conf']
    let l:config = ale#path#FindNearestFile(a:buffer, 'config/' . l:name)

    if !empty(l:config)
      return fnamemodify(l:config, ':p:h:h')
    endif
  endfor

  let l:git = ale#path#FindNearestFileOrDirectory(a:buffer, '.git')

  if !empty(l:git)
    return fnamemodify(substitute(l:git, '[/\\]$', '', ''), ':h')
  endif

  return fnamemodify(bufname(a:buffer), ':p:h')
endfunction

call ale#linter#Define('cook', {
\   'name': 'cook',
\   'lsp': 'stdio',
\   'executable': {b -> ale#Var(b, 'cook_cook_executable')},
\   'command': '%e lsp',
\   'project_root': function('ale_linters#cook#cook#GetProjectRoot'),
\})
