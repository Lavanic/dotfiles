" The stock python syntax leaves calls and class names uncoloured.
syn match pythonCall /\<\h\w*\ze\s*(/
syn match pythonClassName /\<\u\w*\>/
hi def link pythonCall Function
hi def link pythonClassName Type
