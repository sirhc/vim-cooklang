" Vim syntax file
" Language: Cooklang (https://cooklang.org/docs/spec/)
" URL:      https://github.com/sirhc/vim-cooklang

if exists('b:current_syntax')
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

" YAML front matter, only at the very top of the file. Included first, because
" the YAML syntax changes settings that are set again below.
syntax include @cookYaml syntax/yaml.vim
unlet! b:current_syntax

syntax case match
syntax spell toplevel
syntax sync fromstart

" A one-word name ends at white space or punctuation, underscore included.
" Vim already treats Unicode punctuation as outside \k.
syntax iskeyword @,48-57,192-255

" Pattern pieces. When items match at the same position, Vim prefers the one
" defined last, so the order of the definitions below matters.

" {...} on one line, not interrupted by a line comment.
let s:amount = '{\%(\\.\|--\@!\|[^}\\-]\)*}'
" A line break inside a paragraph: the next line isn't blank or a section.
let s:break = '\n\%(\s*$\|=\)\@!'
" Multi-word names stop at braces, other markers, and comments.
let s:char = '\%(\\.\|--\@!\|\[-\@!\|[^{@#~\\[-]\)'
let s:first = '\%(\s\|--\|\[-\)\@!' . s:char
let s:multi = s:first . '\%(' . s:char . '\|' . s:break . '\)*\ze' . s:amount

" Escapes and hard line breaks
syntax match cookEscape /\\./
syntax match cookLineBreak /\\$/

" Ingredients, cookware, and timers
syntax match cookSigil /[@#]?\=\|\~/ contained
syntax cluster cookName contains=cookSigil,cookEscape,@Spell

syntax match cookIngredient /@?\=\k\+/ contains=@cookName nextgroup=cookAmount,cookPreparation
syntax match cookCookware /#?\=\k\+/ contains=@cookName nextgroup=cookAmount,cookPreparation
syntax match cookTimer /\~\k\+/ contains=@cookName nextgroup=cookAmount

execute 'syntax match cookIngredient /@?\=' . s:multi . '/ contains=@cookName nextgroup=cookAmount'
execute 'syntax match cookCookware /#?\=' . s:multi . '/ contains=@cookName nextgroup=cookAmount'
execute 'syntax match cookTimer /\~' . s:multi . '/ contains=@cookName nextgroup=cookAmount'
execute 'syntax match cookTimer /\~\ze\%({\s*}\)\@!' . s:amount . '/ contains=cookSigil nextgroup=cookAmount'

" References to other recipes: @./path/to/recipe{}
execute 'syntax match cookRecipe /@?\=\%(\.\.\=\/\)\@=' . s:multi . '/ contains=cookSigil,cookEscape,@NoSpell nextgroup=cookAmount'

" Amounts: {quantity%unit}, {=quantity%unit}
execute 'syntax region cookAmount matchgroup=cookDelimiter start=/{\%(' . s:amount[1:] . '\)\@=/ skip=/\\./ end=/}/ contained oneline'
      \ . ' contains=cookQuantity,cookNumber,cookFixed,cookUnitSeparator nextgroup=cookPreparation'
syntax match cookQuantity /[^[:space:]%}=]\%(\\.\|[^%}\\]\)*/ contained contains=cookEscape
syntax match cookFixed /\%({\s*\)\@<==/ contained
syntax match cookUnitSeparator /%/ contained nextgroup=cookUnit
syntax match cookUnit /\%(\\.\|[^}\\]\)\+/ contained contains=cookEscape

" Integer, decimal, fraction, or mixed number, and ranges of those. Anything
" else, such as "a few" or "1-2 handfuls", is a text quantity.
let s:number = '\%(\d*\.\d\+\|\%(\d\+\s\+\)\=\d\+\s*\/\s*\d\+\|\d\+\)'
execute 'syntax match cookNumber /' . s:number . '\%(\s*[-–—]\s*' . s:number . '\)\=\ze\s*[%}]/ contained'

" Preparation: @onion{1}(finely chopped)
syntax region cookPreparation matchgroup=cookDelimiter start=/(\%([^)]*)\)\@=/ skip=/\\./ end=/)/ contained oneline contains=cookEscape,@Spell

" Sections: = Name, == Name ==
syntax match cookSection /^=\+\%(\\.\|[^=\\]\)*=*\s*\%(--.*\)\=$/ contains=cookSectionMarker,cookEscape,@cookComments,@Spell
syntax match cookSectionMarker /=\+/ contained

" Notes: a paragraph that starts with ">". A ">" later in a step is just text,
" so look at the previous line: blank, a section, old metadata, or a comment.
let s:before = '\%(\%^\|^\s*\n\|^=.*\n\|^>>.*\n\|^\s*--.*\n\|-\]\s*\n\)\@<='
execute 'syntax match cookNote /' . s:before . '>.*\%(' . s:break . '.*\)*/'
      \ . ' contains=cookNoteMarker,cookNoteEmphasis,cookNoteStrong,cookNoteLink,cookEscape,cookLineBreak,@cookComments,@Spell'
syntax match cookNoteMarker /^>/ contained

" Notes allow a little Markdown: emphasis, strong emphasis, and links.
for [s:group, s:mark, s:not] in [['Emphasis', '\*', '*'], ['Emphasis', '_', '_'], ['Strong', '\*\*', '*'], ['Strong', '__', '_']]
  execute 'syntax match cookNote' . s:group
        \ . ' /\%(\w\|' . s:mark[: 1] . '\)\@1<!' . s:mark . '[[:space:]' . s:not . ']\@!'
        \ . '\%(\\.\|[^\\' . s:not . ']\|' . s:break . '\)\+'
        \ . '\s\@1<!' . s:mark . '\%(\w\|' . s:mark[: 1] . '\)\@!/ contained contains=cookNoteLink,cookEscape,@Spell'
endfor
syntax match cookNoteLink /\[-\@!\%(\\.\|[^]\\]\)*\](\s*\%(<[^>]*>\|[^[:space:])]\+\)[^)]*)/ contained contains=cookNoteUrl,cookEscape
syntax match cookNoteUrl /\](\zs[^)]*\ze)/ contained contains=@NoSpell

" Metadata, old style (deprecated): >> key: value
syntax match cookMetadata /^>>.*$/ contains=cookMetadataMarker,@cookComments
syntax match cookMetadataMarker /^>>/ contained nextgroup=cookMetadataKey skipwhite
syntax match cookMetadataKey /[^:[:space:]][^:]*\ze:/ contained

" Comments
syntax cluster cookComments contains=cookComment,cookBlockComment
syntax keyword cookTodo TODO FIXME XXX NOTE contained
syntax match cookComment /--.*$/ contains=cookTodo,@Spell
syntax region cookBlockComment start=/\[-/ end=/-\]/ contains=cookTodo,@Spell

" Front matter. Defined last, so that "---" isn't taken for a comment.
syntax region cookFrontMatter matchgroup=cookDelimiter start=/\%^---\s*$/ end=/^---\s*$/ keepend contains=@cookYaml

highlight default link cookIngredient     Identifier
highlight default link cookRecipe         Underlined
highlight default link cookCookware       Type
highlight default link cookTimer          Function
highlight default link cookSigil          Operator
highlight default link cookDelimiter      Delimiter
highlight default link cookQuantity       String
highlight default link cookNumber         Number
highlight default link cookFixed          Operator
highlight default link cookUnitSeparator  Delimiter
highlight default link cookUnit           Statement
highlight default link cookPreparation    String
highlight default link cookSection        Title
highlight default link cookSectionMarker  Delimiter
highlight default link cookNote           SpecialComment
highlight default link cookNoteMarker     Delimiter
highlight default link cookNoteLink       Underlined
highlight default link cookNoteUrl        String
highlight default cookNoteEmphasis term=italic cterm=italic gui=italic
highlight default cookNoteStrong term=bold cterm=bold gui=bold
highlight default link cookMetadata       String
highlight default link cookMetadataMarker Delimiter
highlight default link cookMetadataKey    Identifier
highlight default link cookEscape         SpecialChar
highlight default link cookLineBreak      SpecialChar
highlight default link cookComment        Comment
highlight default link cookBlockComment   Comment
highlight default link cookTodo           Todo

unlet s:amount s:break s:char s:first s:multi s:number s:before s:group s:mark s:not

let b:current_syntax = 'cook'

let &cpo = s:cpo_save
unlet s:cpo_save
