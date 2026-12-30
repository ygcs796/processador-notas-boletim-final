# Processador de Notas e Boletim de Turmas

## Ideia do Projeto

Este projeto é uma ferramenta de linha de comando (CLI) desenvolvida em **Ruby** para automatizar a leitura, validação, cálculo e geração de boletins escolares a partir de arquivos de texto estruturados. Ele foi criado como um projeto prático de consolidação dos fundamentos da linguagem Ruby.

## O que a ferramenta resolve

Em vez de calcular médias, conceitos e filtrar aprovados manualmente, a ferramenta:

- **Lê e valida** registros de alunos a partir de um arquivo `.txt` no formato `Nome,Turma,Nota1,Nota2`.
- **Trata falhas de entrada** (linhas malformadas, valores não numéricos, tipos inválidos ou notas fora do intervalo `0..10`) sem interromper o processamento dos demais alunos.
- **Calcula** médias, conceitos (`A` a `F`) e status de aprovação com base em uma nota mínima definida pelo usuário.
- **Agrupa e ordena** os resultados por turma e por nome do aluno.
- **Aplica bônus** (`+0.5`, limitado a `10.0`) apenas para os alunos aprovados de cada turma.
- **Gera um relatório resumido** (`relatorio-final.txt`) contendo estatísticas gerais, contagem por conceito, boletim detalhado por turma e log de ocorrências/erros.

## Público-alvo

Professores e monitores.

## Assuntos de Ruby abordados na solução

A lista abaixo reflete os conceitos revisados no arquivo `processador-notas-boletim.rb` em comparação com o escopo planejado:

- [x] **Condicionais** (`if`/`else`, `not`, operador ternário `?:`)
- [x] **`case` / `when` com intervalos (`Range`)** (cálculo de conceitos `9..10`, `7..9`, etc.)
- [x] **Laços e iteradores** (`each`, `File.foreach`, `next`)
- [x] **`Array` e `Hash` com símbolos** (armazenamento de alunos e erros)
- [x] **Encadeamento de métodos em coleções** (`select`, `map`, `sort`, `sort_by`, `to_h`, `transform_values`, `transform_keys`)
- [x] **Métodos com retorno implícito e predicado `?`** (`tirar_media`, `calculando_conceito`, `notaForaDoLimite?`)
- [x] **Blocos** (`do...end` e `{...}` usados nos iteradores e na leitura/escrita de arquivos)
- [x] **Tratamento de erros** (`begin` / `rescue` com exceções específicas como `ArgumentError`, `TypeError` e erros de `Errno`/`IOError`, além de `ensure`)
- [x] **Manipulação de arquivos (`File`)** (`File.exist?`, `File.foreach`, `File.open` para escrita)
- [x] **`Enumerable`** (`each_with_index`, `tally`, `group_by`)
- [ ] **Negação condicional com `unless`** (ainda não utilizado no código)
- [ ] **Procs e Lambdas** (ainda não utilizados no código)
- [ ] **Classes e Objetos** (`class`, `initialize`, `attr_accessor`, `attr_reader`, `to_s`)
- [ ] **Herança e `super`** (ainda não utilizados no código)
- [ ] **Módulos e Mixins** (`module`, `include`, `extend`)
- [ ] **Captura de objeto de exceção (`=> e`) e debug com `inspect`** (ainda não utilizados no código)

## Como testar no terminal

0. **Caso você queira clonar o repositório**, pule o passo 1. Se não, baixe o código e siga para o passo 1.

1. **Crie um arquivo de entrada** (ex.: `alunos.txt`) na mesma pasta do script/código com o seguinte conteúdo:

```text
Ana Silva,A,9.0,10.0
Bruno Lima,B,5.5,6.5
Carla Souza,A,7.0,8.0
Diego,B,abc,8.0
# linha de comentário ou em branco para testar leitura
Eva,A,0,0
```

2. **Execute o programa** pelo terminal:

```bash
ruby processador-notas-boletim_2.rb
```

3. **Responda às perguntas** no terminal:
   - Quando solicitado o arquivo, digite: `alunos.txt`
   - Quando solicitado a nota mínima para aprovação, digite: `7.0`

4. **Confira o arquivo gerado**: abra o arquivo `relatorio-final.txt` criado na mesma pasta.

## Saída esperada

### No terminal

```text
Seja bem-vindo ao Processador de Notas
Me diga qual arquivo está com as notas do seus alunos:
alunos.txt
Peguei o seu arquivo.
Qual é a nota mínima para aprovação?
7.0
Encerrando programa...
```

### No arquivo `relatorio-final.txt`

```text
========================================
BOLETIM DE TURMAS - RELATÓRIO RESUMIDO
========================================
Arquivo de origem: alunos.txt
Política: aprovação >= 7.0 | bônus +0.5 (máx. 10.0)

RESUMO GERAL
- Registros lidos: 6
- Válidos processados: 4
- Ignorados / erros: 2 (ver seção de ocorrências)
- Contagem por conceito: {"A"=>1, "B"=>1, "C"=>1, "F"=>1}

TURMA A
1. Ana Silva | Média: 9.5 | Conceito: A | Status: Aprovado
2. Carla Souza | Média: 7.5 | Conceito: B | Status: Aprovado
3. Eva | Média: 0.0 | Conceito: F | Status: Reprovado
- Média ajustada (aprovados): {"Ana Silva"=>10.0, "Carla Souza"=>8.0}

TURMA B
1. Bruno Lima | Média: 6.0 | Conceito: C | Status: Reprovado
- Média ajustada (aprovados): {}

OCORRÊNCIAS / ERROS
- Linha 4: ArgumentError / formato inválido (Diego,B,abc,8.0)
- Linha 5: TypeError / formato inválido (# linha de comentário ou em branco para testar leitura)
```