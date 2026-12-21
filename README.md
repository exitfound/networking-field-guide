# Network Private Guide

Конспект по компьютерным сетям на русском языке, свёрстанный как книга.

| Модуль | Объём | |
| --- | --- | --- |
| 01. Введение в сети | 517 страниц, 106 рисунков | **[Читать PDF](pdf/Network%20Private%20Guide%20%E2%80%93%20Module%2001.%20%D0%92%D0%B2%D0%B5%D0%B4%D0%B5%D0%BD%D0%B8%D0%B5%20%D0%B2%20%D1%81%D0%B5%D1%82%D0%B8.pdf)** |

![Страницы книги](docs/preview.png)

## Модуль 01. Введение в сети

| Глава | О чём |
| --- | --- |
| 1. Network Concept | модели OSI и TCP/IP, инкапсуляция, базовые понятия |
| 2. Physical Layer | кодирование, медные и оптические кабели, топологии |
| 3. Data-link Layer | Ethernet, кадры, CSMA/CD, стандарты IEEE 802.3, ARP |
| 4. Network Layer | IPv4, IPv6, ICMP, Neighbor Discovery |
| 5. Transport Layer | TCP, UDP |
| 6. Application Layer | HTTP/1.1, HTTP/2, DNS, SMTP, POP3, IMAP, FTP, TFTP |

## Сборка

Нужны [Typst](https://github.com/typst/typst) 0.15 или новее и шрифты Source Serif Pro, Source Sans 3 и Source Code Pro.

```sh
sh build.sh       # все модули
sh build.sh 01    # один модуль
```

## Структура

```
module-01/    текст модуля: main.typ и главы в chapters/
template/     общее оформление: стили, схемы, графики
images/       общие фотографии и значки
pdf/          готовые книги
```

Нашли ошибку? Откройте issue и укажите модуль и номер страницы.

## Лицензия

[CC BY-NC 4.0](LICENSE): книгу можно свободно копировать, распространять и перерабатывать в некоммерческих целях с указанием автора (exitfound) и ссылки на этот репозиторий. Сторонние изображения и товарные знаки принадлежат их владельцам.
