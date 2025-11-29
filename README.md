# API de Cabeleireiro - Haskell + Servant + PostgreSQL

API REST para sistema de agendamento de cabeleireiro, desenvolvida em Haskell usando Servant e PostgreSQL.

## 📋 Funcionalidades

- **Gestão de Usuários**: CRUD completo para cabeleireiros e clientes
  - Login com email e senha
  - Busca por email
  - Senha não exposta nas listagens (segurança)
- **Gestão de Serviços**: Criar e gerenciar serviços oferecidos (corte, barba, coloração, etc)
  - Suporte a imagens em base64
  - Preços em formato decimal preciso
- **Gestão de Agendamentos**: Sistema completo de agendamento de horários
  - Validação para impedir auto-agendamento
  - Timestamps compatíveis com PostgreSQL

## 🛠️ Tecnologias Utilizadas

- **Haskell** - Linguagem de programação funcional
- **Servant** - Framework para criação de APIs REST
- **PostgreSQL** - Banco de dados relacional
- **postgresql-simple** - Biblioteca para comunicação com PostgreSQL
- **Warp** - Servidor HTTP de alta performance
- **Scientific** - Tipo preciso para valores decimais
- **Stack** - Gerenciador de build do Haskell

## 📦 Estrutura do Projeto

```
HaskellAPI/
├── app/
│   └── Main.hs              # Arquivo principal que inicia o servidor (0.0.0.0:8080)
├── src/
│   ├── Models.hs            # Definição dos tipos de dados com conversões JSON
│   ├── Database.hs          # Configuração e conexão com PostgreSQL
│   ├── API.hs               # Definição das rotas da API com Servant
│   └── Handlers.hs          # Implementação dos handlers com tratamento de erros
├── sql/
│   └── init.sql             # Script de inicialização do banco de dados
├── package.yaml             # Configuração de dependências (incluindo scientific)
├── stack.yaml               # Configuração do Stack
└── README.md                # Este arquivo
```

## 🚀 Como Executar

### Pré-requisitos

1. **Instalar o Stack** (gerenciador de build do Haskell):
   - Windows: Baixe de https://docs.haskellstack.org/en/stable/install_and_upgrade/
   - Ou use chocolatey: `choco install haskell-stack`

2. **Instalar PostgreSQL**:
   - Windows: Baixe de https://www.postgresql.org/download/windows/
   - Configuração padrão: usuário `postgres`, senha `postgres`, porta `5432`

### Configuração do Banco de Dados

1. Abra o PostgreSQL (pgAdmin ou psql)

2. Crie o banco de dados:
```sql
CREATE DATABASE salaoohana;
```

3. Execute o script de inicialização:
```bash
psql -U postgres -d salaoohana -f sql/init.sql
```

4. **Ajuste a conexão** em `src/Database.hs` se necessário:
```haskell
connectionString = "host=localhost port=5432 dbname=salaoohana user=postgres password=SUA_SENHA"
```

### Compilar e Executar

1. Entre no diretório do projeto:
```bash
cd "c:\Users\jaopl\OneDrive\Área de Trabalho\trabalhos\HaskellAPI"
```

2. Compile o projeto (primeira vez pode demorar - baixa dependências):
```bash
stack build
```

3. Execute a aplicação:
```bash
.\.stack-work\dist\f1a1ac53\build\haskell-salao-api-exe\haskell-salao-api-exe.exe
```

4. O servidor estará rodando em: **http://0.0.0.0:8080** (acessível na rede local)

## 🔐 Autenticação

A API possui dois endpoints para autenticação:

**Login com email e senha:**
```bash
curl "http://0.0.0.0:8080/usuarios/login?email=pedro@example.com&senha=123456"
```

**Buscar usuário por email:**
```bash
curl "http://0.0.0.0:8080/usuarios/email?email=pedro@example.com"
```

## 📡 Endpoints da API

### Usuários

| Método | Endpoint | Descrição |
|--------|----------|-------- ---|
| GET | `/usuarios` | Lista todos os usuários (sem senhas) |
| POST | `/usuarios` | Cria um novo usuário |
| GET | `/usuarios/:id` | Busca usuário por ID |
| PUT | `/usuarios/:id` | Atualiza usuário |
| DELETE | `/usuarios/:id` | Deleta usuário |
| GET | `/usuarios/login?email=X&senha=Y` | Login com email e senha |
| GET | `/usuarios/email?email=X` | Busca usuário por email |

**Exemplo de JSON para criar usuário:**
```json
{
  "nome": "Pedro Oliveira",
  "email": "pedro@example.com",
  "senha": "123456",
  "telefone": "11987654321",
  "tipo": "cliente"
}
```

### Serviços

| Método | Endpoint | Descrição |
|--------|----------|-----------|
| GET | `/servicos` | Lista todos os serviços |
| POST | `/servicos` | Cria um novo serviço |
| GET | `/servicos/:id` | Busca serviço por ID |
| PUT | `/servicos/:id` | Atualiza serviço |
| DELETE | `/servicos/:id` | Deleta serviço |

**Exemplo de JSON para criar serviço:**
```json
{
  "nome": "Corte Masculino",
  "descricao": "Corte tradicional",
  "preco": 50.00,
  "imagem": null,
  "usuarioId": 1
}
```

### Agendamentos

| Método | Endpoint | Descrição |
|--------|----------|-----------|
| GET | `/agendamentos` | Lista todos os agendamentos |
| POST | `/agendamentos` | Cria um novo agendamento |
| GET | `/agendamentos/:id` | Busca agendamento por ID |
| PUT | `/agendamentos/:id` | Atualiza agendamento |
| DELETE | `/agendamentos/:id` | Deleta agendamento |

**Exemplo de JSON para criar agendamento:**
```json
{
  "clienteId": 2,
  "usuarioId": 1,
  "servicoId": 1,
  "dataHora": "2025-11-29T14:30:00",
  "status": "pendente",
  "observacoes": "Cliente prefere corte curto"
}
```

**IMPORTANTE:** `clienteId` e `usuarioId` devem ser diferentes (cliente ≠ cabeleireiro).

## 🧪 Testando a API

### Usando curl (PowerShell)

**Listar usuários:**
```powershell
curl http://0.0.0.0:8080/usuarios
```

**Criar usuário:**
```powershell
curl -X POST http://0.0.0.0:8080/usuarios -H "Content-Type: application/json" -d '{\"nome\":\"Ana Silva\",\"email\":\"ana@example.com\",\"senha\":\"123456\",\"telefone\":\"11999887766\",\"tipo\":\"cliente\"}'
```

**Buscar usuário por ID:**
```powershell
curl http://0.0.0.0:8080/usuarios/1
```

**Login:**
```powershell
curl "http://0.0.0.0:8080/usuarios/login?email=ana@example.com&senha=123456"
```

### Usando Postman ou Insomnia

1. Baixe Postman (https://www.postman.com/) ou Insomnia (https://insomnia.rest/)
2. Importe as rotas listadas acima
3. Configure o Content-Type para `application/json`
4. Teste os endpoints

## 📚 Explicação do Código

### Models.hs
Define os tipos de dados da aplicação:
- `Usuario`: Representa cabeleireiros e clientes
- `Servico`: Serviços oferecidos (corte, barba, etc)
- `Agendamento`: Agendamentos entre clientes e cabeleireiros

Cada tipo tem instâncias de:
- `ToJSON`/`FromJSON` - Conversão para/de JSON (para a API)
- `FromRow`/`ToRow` - Conversão para/do PostgreSQL

### Database.hs
Gerencia a conexão com PostgreSQL:
- `getConnection`: Cria conexão com o banco
- `initDB`: Cria as tabelas se não existirem

### API.hs
Define as rotas usando Servant:
- Usa TypeOperators (`:>`, `:<|>`) para compor rotas
- Especifica métodos HTTP (GET, POST, PUT, DELETE)
- Define tipos de entrada/saída (JSON)

### Handlers.hs
Implementa a lógica de cada endpoint:
- Executa queries SQL usando postgresql-simple
- Retorna resultados em formato JSON
- Trata erros (ex: 404 quando não encontra registro)

### Main.hs
Inicia o servidor:
- Conecta ao banco
- Inicializa as tabelas
- Inicia servidor Warp na porta 8080

## 🔧 Possíveis Melhorias

- [ ] Adicionar autenticação JWT
- [ ] Implementar paginação nas listagens
- [ ] Adicionar filtros de busca
- [ ] Implementar validações mais robustas
- [ ] Adicionar testes unitários e de integração
- [ ] Usar variáveis de ambiente para configuração
- [ ] Adicionar CORS para uso com frontend
- [ ] Implementar migrations com uma biblioteca específica
- [ ] Adicionar logging estruturado

## 📝 Licença

Este projeto é de código aberto e está disponível sob a licença BSD3.

## 👨‍💻 Autor

Desenvolvido para estudo de Haskell + Servant + PostgreSQL

---

**Dúvidas?** Consulte a documentação:
- Servant: https://docs.servant.dev/
- PostgreSQL-Simple: https://hackage.haskell.org/package/postgresql-simple
- Stack: https://docs.haskellstack.org/
