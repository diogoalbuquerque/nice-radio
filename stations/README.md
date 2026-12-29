# Lista de estações

O app baixa a lista de rádios dos 11 países e os logos daqui (publicados na
Cloudflare), não direto da Radio Browser. A pipeline
`.github/workflows/stations.yml` atualiza tudo **toda segunda-feira** e também
**na hora** em que você muda `overrides.json` ou `custom_logos/`. No celular, a
lista é baixada ao abrir o app e, com ele aberto há mais de um dia, ao voltar
para ele.

| Arquivo | Quem mexe | Para quê |
|---|---|---|
| `overrides.json` | **você** | esconder, renomear, trocar stream, adicionar rádio |
| `verified.json` | **você** | estado conferido à mão das rádios de outros países |
| `custom_logos/<id>.png` | **você** | logo escolhido por você (ganha do automático) |
| `lists/<código>.json` | pipeline | a lista publicada de cada lugar (ver abaixo) |
| `lists/regions.json` | pipeline | quantas rádios cada estado de fora do Brasil tem (o app esconde os vazios) |
| `logos/<id>.png` | pipeline | logos achados automaticamente |
| `logos_missing.json` | pipeline | rádios sem logo (o app mostra as iniciais) |

## Códigos dos lugares

| Código | O que é |
|---|---|
| `SP` | estado do Brasil |
| `UY` | país inteiro (até 150, as mais votadas): só controle interno, o app não mostra |
| `UY-MO`, `US-CA` | estado de outro país (até 50 rádios) |

Fora do Brasil, muita rádio não informa o estado. A pipeline descobre pelo
rótulo, depois pela cidade no nome da rádio e, por último, pelas coordenadas
(tabela `tool/cities.json`, dados do [GeoNames](https://www.geonames.org), CC BY
4.0). As que ficam sem pista **não aparecem no app**: marque o estado em `verified.json`.

## Como achar o id de uma rádio

Abra `lists/<código>.json` (ex.: `lists/SP.json`), procure pelo nome e copie o
valor de `"stationuuid"`.

## `verified.json`

Rádios de outros países conferidas uma a uma, pelo id. Vale mais do que o
cadastro da Radio Browser:

```json
"<id>": {"name": "Fm San Ramón", "region": "UY-CA", "city": "San Ramón", "source": "https://…"}
```

- **region**: o código da lista do estado (`UY-CA`). Sem prova, não coloque: a
  rádio não aparece no app.
- **logo**: `false` tira um logo errado; o app mostra as iniciais.
- **weak**: `true` marca prova fraca (um só diretório pouco confiável): confira
  quando puder.
- **name**, **city** e **source** são só para você saber de onde veio.
- Redes nacionais (BBC, RFM, ADN) ficam no estado da sede.

## `overrides.json`

```json
{
 "hide": ["963fa65f-0601-11e8-ae97-52543be04c81"],
 "rename": {"531fced7-b22b-11e8-afe1-52543be04c81": "Antena 1 São Paulo"},
 "stream": {"<id>": "https://novo-endereco-do-stream"},
 "add": [
  {
   "id": "manual-sp-minha-radio",
   "state": "São Paulo",
   "name": "Minha Rádio 99,9 FM",
   "stream": "https://endereco-do-stream",
   "homepage": "https://site-da-radio (opcional, para achar o logo)"
  }
 ]
}
```

- **hide**: some com a rádio. A pipeline já junta sozinha as cópias de uma
  mesma rádio (mesma frequência FM e uma palavra do nome em comum, ex.:
  "Melodia FM 97.5" e "Rádio Melodia 97,5 FM"), mantendo a mais votada; use
  `hide` para os casos que ela não pega.
- **rename**: troca o nome. Mantenha a frequência no nome ("98,1 FM") — o app
  ordena por ela.
- **stream**: troca o endereço do áudio.
- **add**: rádio que não existe na Radio Browser. O `id` precisa começar com
  `manual-` e **nunca deve mudar** depois de publicado (as favoritas das
  pessoas usam o id). `state` é o nome do estado com acento no Brasil
  (`São Paulo`) ou o código em outros países (`UY`, `US-CA`). Para aparecer no
  país e no estado, adicione duas vezes, com ids diferentes.

Se o arquivo tiver erro, a pipeline falha e **nada é publicado** — o app segue
com a lista anterior. O erro aparece em *Actions → Stations* no GitHub.

## Logo próprio

Coloque um PNG quadrado (de preferência 160×160 ou maior) em
`custom_logos/<id>.png` e faça o push.

## Rodar na mão

No GitHub: *Actions → Stations → Run workflow*. No computador:
`python3 tool/build_stations.py --site build/stations-site` (precisa de
`pip install pillow`).
