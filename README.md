<h1 align="center">✅ To Do List API</h1>

<p align="center">
  API de lista de tarefas: cada pessoa cria a sua conta e cadastra, lista e atualiza as próprias tarefas, com login por usuário e senha. Feita em Java com Spring Boot.
</p>

<p align="center">
  <img alt="Prévia: a coleção de requisições no Apidog, com a tarefa cadastrada voltando em JSON" src="./readme/banner.jpg" width="100%">
</p>

## 📌 Sobre

Fiz esse projeto acompanhando as cinco aulas do **Curso online de Java**, da [Rocketseat](https://www.rocketseat.com.br/), com a Dani Leão. O projeto é uma API REST, sem telas: as requisições são feitas por um cliente de API, como o Apidog usado nas aulas, e as respostas vêm em JSON.

| Aula | O que entra no projeto |
|---|---|
| 1 | Configuração do ambiente (Java 17, Maven, VS Code e cliente de API), projeto criado no Spring Initializr, primeiro controller e a rota de cadastro de usuário |
| 2 | Lombok, Spring Data JPA com o banco H2, repositório de usuários e bloqueio de usuário repetido |
| 3 | Senha criptografada com BCrypt, model e repositório das tarefas e o filtro de autenticação com Basic Auth |
| 4 | Validação das datas, listagem das tarefas do usuário e atualização de tarefa só com os campos enviados |
| 5 | Limite de 50 caracteres no título com tratamento de exceções, permissão na atualização, Dockerfile e deploy no Render |

Como o código está organizado (dentro de `src/main/java/br/com/danieleleao/todolist`):

| Pasta | O que tem |
|---|---|
| [`user/`](src/main/java/br/com/danieleleao/todolist/user) | Model, repositório e controller dos usuários |
| [`task/`](src/main/java/br/com/danieleleao/todolist/task) | Model, repositório e controller das tarefas |
| [`filter/`](src/main/java/br/com/danieleleao/todolist/filter) | Filtro que confere o usuário e a senha antes das rotas de tarefas |
| [`utils/`](src/main/java/br/com/danieleleao/todolist/utils) | Função que copia só os campos preenchidos de um objeto para outro |
| [`errors/`](src/main/java/br/com/danieleleao/todolist/errors) | Tratamento dos erros que voltam para quem chamou a API |

## ✨ Funcionalidades

| Método | Rota | Login | O que faz |
|---|---|---|---|
| `POST` | `/users/` | Não | Cadastra um usuário (`name`, `username` e `password`) |
| `POST` | `/tasks/` | Sim | Cadastra uma tarefa (`title`, `description`, `priority`, `startAt` e `endAt`) |
| `GET` | `/tasks/` | Sim | Lista as tarefas do usuário que fez o login |
| `PUT` | `/tasks/{id}` | Sim | Atualiza só os campos enviados de uma tarefa |

- **Senha guardada com BCrypt**, nunca em texto puro, e sem aparecer nas respostas
- **Login por Basic Auth** nas rotas de tarefas: o usuário e a senha vão no cabeçalho `Authorization`, e a API responde `401` se estiverem errados
- **Cada usuário só vê e altera as próprias tarefas**
- **Validações**: usuário repetido, datas no passado, data de início depois da data de término e título com mais de 50 caracteres voltam `400` com uma mensagem explicando o erro
- **Banco H2 em memória**, com o console em `http://localhost:8080/h2-console` (JDBC URL `jdbc:h2:mem:todolist`, usuário e senha `admin`). Os dados somem quando a API é desligada

## ▶️ Como executar

Precisa ter instalado o **Java 17, 21 ou 25** (JDK). Não precisa instalar o Maven: o `mvnw` baixa ele sozinho na primeira vez.

```bash
# Windows
mvnw.cmd spring-boot:run

# Linux/Mac
sh mvnw spring-boot:run
```

A API sobe em `http://localhost:8080`. No VS Code, com o **Extension Pack for Java**, também dá para rodar pelo botão **Run** em cima do `main` do `TodolistApplication.java`.

Para testar as rotas, o arquivo [`requests.http`](requests.http) tem uma requisição de cada tipo, prontas para a extensão **REST Client** do VS Code. Também dá para usar o Apidog, o Insomnia ou o Postman, escolhendo **Basic Auth** na aba de autenticação.

Exemplo de tarefa:

```json
{
  "description": "Tarefa para gravar aula de Spring Boot",
  "title": "Gravação de aula",
  "priority": "ALTA",
  "startAt": "2030-10-06T12:30:00",
  "endAt": "2030-10-06T15:30:00"
}
```

**Com Docker e deploy no Render (opcional)**

```bash
docker build -t todolist .
docker run -p 8080:8080 todolist
```

Para publicar como nas aulas, crie um **Web Service** no [Render](https://render.com/) apontando para o repositório e escolha **Docker** como runtime. No plano gratuito a API "dorme" depois de um tempo parada e a primeira requisição demora para responder.

## 🔧 O que eu mudei nesta revisão

Revisei o projeto antes de publicar com a ajuda do **Claude**. Ele me ajudou a revisar o código inteiro, encontrar e corrigir os bugs e fazer estas mudanças em relação ao código das aulas. As rotas, os campos e as mensagens continuam os mesmos.

**Autenticação e usuários**

- **Requisição sem login derrubava a API com erro `500`.** O filtro lia o cabeçalho `Authorization` sem conferir se ele existia, então chamar `/tasks/` sem login (ou com um login mal formatado) estourava um `NullPointerException`. Agora volta `401`, como acontece com a senha errada.
- **Senhas com `:` não funcionavam no login**, porque o texto era quebrado em todos os `:`. Agora só o primeiro separa o usuário da senha.
- **A senha criptografada voltava na resposta do cadastro.** Agora o campo `password` só é lido na requisição e nunca aparece no JSON de resposta.
- **Cadastro sem `username` ou `password`** dava erro `500` ao criptografar a senha. Agora volta `400` avisando que os campos são obrigatórios.
- **Tirei os `System.out.println` de teste** que mostravam o caminho de cada requisição no terminal.

**Tarefas**

- **Dava para alterar o dono ou o id de uma tarefa pelo JSON.** Como o `PUT` copia todos os campos enviados, mandar `idUser` passava a tarefa para outro usuário, e mandar `id` no cadastro sobrescrevia uma tarefa que já existia. Agora `id`, `idUser` e `createdAt` são preenchidos só pela API.
- **Cadastrar tarefa sem `startAt` ou `endAt`** dava erro `500`. Agora volta `400` com uma mensagem.
- **A atualização salvava a tarefa duas vezes** (`save` dentro de outro `save`). Agora salva uma vez só.
- **A atualização aceitava data de início depois da data de término.** Agora ela faz a mesma checagem do cadastro.
- **Um id de tarefa que não é UUID** na URL do `PUT` voltava um erro genérico do Spring. Agora volta `400` com "Tarefa não encontrada", como acontece com um id que não existe.
- **Mandar `"title": null`** quebrava a checagem dos 50 caracteres.

**Projeto**

- **Troquei o `@GeneratedValue(generator = "UUID")` por `@GeneratedValue(strategy = GenerationType.UUID)`**, que é o jeito do próprio JPA de gerar UUIDs e não depende de um gerador com esse nome.
- **Atualizei o Spring Boot da versão 3.1.3 para a 3.5** e fixei o Lombok numa versão que funciona com o Java 17 até o 25. O Lombok da aula não compila nos Java mais novos e, a partir do Java 23, o Maven só roda o Lombok se ele estiver configurado como annotation processor no `pom.xml`, o que também foi feito.
- **O Dockerfile usava a imagem `openjdk`**, que foi descontinuada. Agora o build usa a imagem do Maven com o Java 17 e a API roda na imagem `eclipse-temurin`. Também criei o `.dockerignore`.
- **Adicionei o `mvnw`**, para rodar o projeto sem instalar o Maven, e o `requests.http` com as requisições de exemplo.

## 🛠️ Tecnologias

- Java 17
- [Spring Boot](https://spring.io/projects/spring-boot) (Spring Web, Spring Data JPA e DevTools)
- [H2 Database](https://www.h2database.com/) (banco em memória)
- [Lombok](https://projectlombok.org/)
- [BCrypt](https://github.com/patrickfav/bcrypt) (criptografia das senhas)
- Maven
- Docker e [Render](https://render.com/) (deploy)
- Apidog (testes das rotas)

## 🧠 O que eu aprendi

- Configurar o ambiente de Java no VS Code e criar um projeto no **Spring Initializr**
- Como o **Maven** organiza o projeto e as dependências no `pom.xml`
- Os tipos básicos do Java e os modificadores de acesso (`public`, `private`, `protected`)
- Criar rotas com `@RestController`, `@RequestMapping`, `@GetMapping`, `@PostMapping` e `@PutMapping`, e ler o corpo da requisição com `@RequestBody` e parâmetros da URL com `@PathVariable`
- Devolver respostas com status certo usando o `ResponseEntity` e o `HttpStatus`
- Usar o **Lombok** (`@Data`) para não escrever getters e setters na mão
- Mapear classes para tabelas com o **JPA** (`@Entity`, `@Id`, `@Column`, `@CreationTimestamp`) e usar o banco **H2** em memória
- Criar repositórios com o `JpaRepository` e consultas só pelo nome do método, como `findByUsername` e `findByIdUser`
- Injetar dependências com o `@Autowired`
- Criptografar e conferir senhas com o **BCrypt**
- Criar um **filtro** (`OncePerRequestFilter`) que lê o **Basic Auth**, decodifica o Base64, valida o usuário e passa o id dele para o controller
- Trabalhar com datas usando o `LocalDateTime`
- Atualizar só os campos enviados com o `BeanUtils` e o `BeanWrapper`
- Tratar exceções em um só lugar com `@ControllerAdvice` e `@ExceptionHandler`
- Escrever um **Dockerfile** com duas etapas (build e execução) e publicar a API no **Render**

## 🙏 Créditos

Esse é um projeto de estudo feito acompanhando as aulas do **Curso online de Java**, da [**Rocketseat**](https://www.rocketseat.com.br/), com a Dani Leão. A ideia e o código base são do material das aulas. A imagem do topo é um print das requisições sendo testadas na Aula 5.
