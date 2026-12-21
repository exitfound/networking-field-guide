#import "/template/book.typ": *
#show: book

#cover("Network Private Guide", "Module 01", "Введение в сети")

#set heading(numbering: none, outlined: false)
#counter(page).update(1)
= Содержание
#toc()

#set heading(numbering: "1.1", outlined: true)
#include "chapters/01-network-concept.typ"
#include "chapters/02-physical-layer.typ"
#include "chapters/03-data-link-layer.typ"
#include "chapters/04-network-layer.typ"
#include "chapters/05-transport-layer.typ"
#include "chapters/06-application-layer.typ"

#set heading(numbering: none)
= Список иллюстраций
#figure-list()

= Предметный указатель
#term-index()
