" Checks the highlight group of chosen characters. Run with test/run.sh.
set encoding=utf-8
scriptencoding utf-8
let &runtimepath = getcwd() . ',' . $VIMRUNTIME
filetype plugin on
syntax on

let s:count = 0

" Load the lines into a recipe, find each text, and compare the group of its
" first and last characters. '' means no highlighting.
function! s:Check(lines, expected) abort
  enew!
  call setline(1, a:lines)
  setfiletype cook
  let buffer = join(a:lines, "\n")
  for [text, group] in a:expected
    let start = stridx(buffer, text)
    call assert_notequal(-1, start, 'not in the test text: ' . text)
    for offset in [start, start + strlen(text) - 1]
      let before = split(strpart(buffer, 0, offset), "\n", 1)
      let actual = synIDattr(synID(len(before), strlen(before[-1]) + 1, 1), 'name')
      call assert_equal(group, actual, string(text) . ' in ' . string(a:lines))
      let s:count += 1
    endfor
  endfor
endfunction

" Names
call s:Check(['Add @salt and @ground black pepper{} now'], [['Add', ''], ['@', 'cookSigil'], ['salt', 'cookIngredient'], [' and', ''], ['ground black pepper', 'cookIngredient'], ['{}', 'cookDelimiter'], [' now', '']])
call s:Check(['Use @olive-oil, @jalapeño, @salt’s'], [['olive', 'cookIngredient'], ['-oil', ''], ['jalape', 'cookIngredient'], ['ño', 'cookIngredient'], ['salt', 'cookIngredient'], ['’s', '']])
call s:Check(['A @ground black', 'pepper{1%tsp} end'], [['ground', 'cookIngredient'], ['pepper', 'cookIngredient'], ['tsp', 'cookUnit'], ['end', '']])
call s:Check(['Add @salt', '', 'then {x}'], [['salt', 'cookIngredient'], ['then', '']])
call s:Check(['@salt -- the {good} one'], [['salt', 'cookIngredient'], ['-- the {good} one', 'cookComment']])
call s:Check(['@?chilli flakes{} #?guard @? thyme'], [['@?', 'cookSigil'], ['chilli flakes', 'cookIngredient'], ['#?', 'cookSigil'], ['guard', 'cookCookware'], ['@? thyme', '']])
call s:Check(['@ example{}'], [['@ example{}', '']])
call s:Check(['Pour @./sauces/Hollandaise{150%g}.'], [['./sauces/Hollandaise', 'cookRecipe'], ['150', 'cookNumber']])
call s:Check(['a #pot and #potato masher{}'], [['pot', 'cookCookware'], [' and', ''], ['potato masher', 'cookCookware']])
call s:Check(['~{25%minutes} ~eggs{3%min} ~rest now ~{} x'], [['~', 'cookSigil'], ['minutes', 'cookUnit'], ['eggs', 'cookTimer'], ['rest', 'cookTimer'], ['now ~{} x', '']])

" Escapes
call s:Check(['\@salt and @sea salt\{x{}'], [['\@', 'cookEscape'], ['salt and', ''], ['sea salt', 'cookIngredient'], ['\{', 'cookEscape'], ['x', 'cookIngredient']])
call s:Check(['one\', 'two'], [['\', 'cookLineBreak'], ['two', '']])

" Amounts
for s:number in ['1', '1.5', '.5', '1/2', '1 1/2', '2-3', '2 - 3', '2–3', '1/2-1', '1 1/2 - 2']
  call s:Check(['@a{' . s:number . '%g}'], [[s:number, 'cookNumber'], ['%', 'cookUnitSeparator'], ['g', 'cookUnit']])
endfor
for s:text in ['few', '2-', '1-2-3', '2-few', '1-2 handfuls']
  call s:Check(['@a{' . s:text . '}'], [[s:text, 'cookQuantity']])
endfor
call s:Check(['@salt{=1-2%tsp}(finely ground) x'], [['=', 'cookFixed'], ['1-2', 'cookNumber'], ['finely ground', 'cookPreparation'], [' x', '']])
call s:Check(['@salt{2 and so on', 'more'], [['salt', 'cookIngredient'], ['and so on', ''], ['more', '']])

" Sections
call s:Check(['== Filling ==', '@salt'], [['==', 'cookSectionMarker'], ['Filling', 'cookSection'], ['salt', 'cookIngredient']])
call s:Check(['= Dough -- why'], [['Dough', 'cookSection'], ['-- why', 'cookComment']])
call s:Check(['= a = b @salt'], [['= a = b', ''], ['salt', 'cookIngredient']])

" Notes
call s:Check(['> note @salt', 'more @pepper', '', '@oil'], [['note @salt', 'cookNote'], ['more @pepper', 'cookNote'], ['oil', 'cookIngredient']])
call s:Check(['> note', '= Next', '@oil'], [['note', 'cookNote'], ['Next', 'cookSection'], ['oil', 'cookIngredient']])
call s:Check(['step', '> middle @salt'], [['> middle', ''], ['salt', 'cookIngredient']])
call s:Check(['= A', '> **Make ahead:** up *to 3* days, a_b_c, * no'], [['**Make ahead:**', 'cookNoteStrong'], [' up', 'cookNote'], ['*to 3*', 'cookNoteEmphasis'], ['a_b_c, * no', 'cookNote']])
call s:Check(['> See [the guide](https://example.com/x) now'], [['the guide', 'cookNoteLink'], ['https://example.com/x', 'cookNoteUrl'], ['now', 'cookNote']])

" Comments
call s:Check(['a [- TODO b', 'c -] d'], [['[-', 'cookBlockComment'], ['TODO', 'cookTodo'], ['c -]', 'cookBlockComment'], [' d', '']])

" Metadata
call s:Check(['---', 'title: Pie', 'tags: [a, b', '---', '', '@salt'], [['---', 'cookDelimiter'], ['title', 'yamlBlockMappingKey'], ['salt', 'cookIngredient']])
call s:Check(['>> servings: 4', '', '@salt'], [['>>', 'cookMetadataMarker'], ['servings', 'cookMetadataKey'], ['4', 'cookMetadata'], ['salt', 'cookIngredient']])

" File types
for s:name in ['a.cook', 'a.menu']
  execute 'edit! ' . s:name
  call assert_equal('cook', &filetype, s:name)
  call assert_equal('cook', get(b:, 'current_syntax', ''), s:name)
endfor

if empty(v:errors)
  call writefile([s:count . ' checks passed'], '/dev/stdout', 'a')
  qall!
endif
call writefile(v:errors, '/dev/stdout', 'a')
cquit
