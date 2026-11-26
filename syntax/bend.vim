" Syntax highlighting for Bend 2 (.bend).
" Bend 2 has no treesitter grammar, so this is plain pattern matching, built
" from the syntax reference in the Bend guide (`bend guide`).

if exists('b:current_syntax')
  finish
endif

" Comments and holes
syn keyword bendTodo        TODO FIXME XXX LAW PROOF contained
syn match   bendComment     "#.*$" contains=bendTodo,@Spell
syn match   bendHole        "?\h\w*"

" Literals
syn region  bendString      start=+"+ skip=+\\\\\|\\"+ end=+"+ contains=bendEscape,@Spell
syn match   bendEscape      +\\[\\"'nrt0]+ contained
syn match   bendChar        +'\\\?.'+
syn match   bendNumber      "\<\d\+n\?\>"
syn match   bendNumber      "\<\d\+\.\d\+\>"
syn match   bendQuantity    "&[012]\>"

" Keywords
syn keyword bendInclude     import as
syn keyword bendStructure   type is
syn keyword bendKeyword     def law nextgroup=bendDefName skipwhite
syn keyword bendKeyword     for exs where
syn keyword bendConditional match case
syn keyword bendStatement   do return
syn match   bendAttribute   "@unsafe\>"

" Names
syn match   bendDefName     "\h\w*?\?" contained
syn match   bendType        "\<\u\w*\>"
syn keyword bendBuiltinType Type Data Kind Quant
syn match   bendCall        "\<\l\w*\ze!\?("
syn match   bendGpuCall     "!\ze("

" Parameter modifiers: -x erased, +x reusable, ~f template, %e rewrite
syn match   bendModifier    "\%(^\|[({,[:space:]]\)\zs[-+~]\ze\h"
syn match   bendModifier    "\~\ze("
syn match   bendRewrite     "%\ze\%(@\|\h\)"

" Proof forms and operators
syn match   bendReflexivity "{==}"
syn match   bendOperator    "->\|=>\|<-\|<>\|<&>\|++\|==\|!=\|<=\|>=\|\*\*"

hi def link bendComment     Comment
hi def link bendTodo        Todo
hi def link bendHole        Todo
hi def link bendString      String
hi def link bendEscape      SpecialChar
hi def link bendChar        Character
hi def link bendNumber      Number
hi def link bendQuantity    Constant
hi def link bendInclude     Include
hi def link bendStructure   Structure
hi def link bendKeyword     Keyword
hi def link bendConditional Conditional
hi def link bendStatement   Statement
hi def link bendAttribute   PreProc
hi def link bendDefName     Function
hi def link bendType        Type
hi def link bendBuiltinType Type
hi def link bendCall        Function
hi def link bendGpuCall     Special
hi def link bendModifier    Special
hi def link bendRewrite     Special
hi def link bendReflexivity Special
hi def link bendOperator    Operator

let b:current_syntax = 'bend'
