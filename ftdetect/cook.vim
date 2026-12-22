" Recent Vims already detect *.cook; this covers older ones and *.menu (meal
" plans, which are also Cooklang). 'setfiletype' defers to earlier matches.
autocmd BufNewFile,BufRead *.cook,*.menu setfiletype cook
