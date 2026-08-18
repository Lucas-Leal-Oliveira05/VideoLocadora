#Videolocadora

Sistema de gerenciamento de uma videolocadora, desenvolvido em Progress 4GL / OpenEdge ABL, com operações de cadastro, consulta, alteração e exclusão de clientes, filmes e aluguéis.

O projeto foi desenvolvido com foco no aprendizado de programação em Progress 4GL, manipulação de banco de dados, criação de interfaces gráficas e implementação de operações CRUD.

##Funcionalidades

###Clientes

- Cadastro de clientes
- Alteração de clientes
- Exclusão de clientes
- Navegação entre registros
- Validação de dados
- Consulta dos dados cadastrados
- Relatório de clientes

###Filmes

- Cadastro de filmes
- Alteração de filmes
- Exclusão de filmes
- Navegação entre registros
- Cadastro de gênero, valor e sinopse
- Validação de filmes relacionados a aluguéis
- Relatório de filmes

###Aluguéis

- Cadastro de aluguéis
- Alteração de informações do aluguel
- Exclusão de aluguéis
- Navegação entre aluguéis
- Associação de clientes aos aluguéis
- Inclusão de filmes em um aluguel
- Alteração de filmes alugados
- Exclusão de filmes do aluguel
- Cálculo automático do valor total dos itens
- Controle de quantidade de filmes
- Exibição dos filmes associados ao aluguel através de Browse

###Relatórios

O sistema possui relatórios independentes para apresentação dos dados cadastrados:

- Relatório de clientes
- Relatório de aluguéis

Os relatórios são gerados em arquivos `.txt` e podem ser visualizados através do Bloco de Notas.

---

##Tecnologias utilizadas

- Progress 4GL / OpenEdge ABL
- Progress Developer Studio
- Banco de dados Progress
- Arquivos `.p` para os programas
- Arquivos `.i` para componentes reutilizáveis através de `INCLUDE`

---
