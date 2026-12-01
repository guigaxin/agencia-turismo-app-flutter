# Agência de Turismo - Aplicativo Flutter

Aplicativo desenvolvido em Flutter e Dart para gerenciar pacotes de viagens em uma Agência de Turismo, consumindo uma API REST via protocolo HTTP (`http`) para executar operações CRUD completas.

---

## O que você precisa ter instalado

Para rodar o projeto localmente:

- Flutter SDK (versão 3.11 ou superior)
- Git
- Visual Studio Code ou Android Studio (com as extensões Flutter e Dart)
- Emulador Android, simulador iOS ou navegador Web
- API REST de pacotes em execução na porta `3000`

---

## Configuração da URL-base da API

A URL-base está definida no topo do arquivo `lib/main.dart` na constante `baseUrl`:

- **Emulador Android (padrão configurado):** `http://10.0.2.2:3000/pacotes`
- **Simulador iOS / Desktop / Web local:** `http://localhost:3000/pacotes`
- **Dispositivo físico na mesma rede Wi-Fi:** `http://<IP_DA_MAQUINA>:3000/pacotes`
---

## Como rodar o Projeto

1. Clone o repositório:
```bash
git clone (https://github.com/guigaxin/agencia-turismo-app-flutter.git)
```

2. Entre na pasta do projeto:
```bash
cd agencia-turismo-app-flutter
```

3. Baixe as dependências:
```bash
flutter pub get
```

4. Execute o aplicativo:
```bash
flutter run
```

## Funcionalidades do Aplicativo

A aplicação consome o recurso `/pacotes` da API REST e navega entre duas telas (`TelaListaPacotes` e `TelaFormularioPacote`).

| Requisito | Operação | Comportamento |
|---|---|---|
| 1. Listagem | `GET /pacotes` | Carrega os registros da API e exibe **Destino**, **Transporte** e **Preço** |
| 2. Cadastro | `POST /pacotes` | Botão **Novo Pacote** abre o formulário em branco com os três campos obrigatórios para cadastrar |
| 3. Edição | `PUT /pacotes/:id` | Tocar em um item abre o formulário preenchido e atualiza os dados preservando o `id` |
| 4. Exclusão | `DELETE /pacotes/:id` | Ícone de lixeira solicita confirmação antes de remover o pacote na API |
| 5. Validação e Erros | HTTP / Formulário | Impede campos vazios ou preço inválido, atualiza a listagem e exibe alerta se a API falhar |

---

## Exemplo de registro

Corpo JSON enviado nas requisições `POST /pacotes` e `PUT /pacotes/:id`:

```json
{
  "destino": "Caldas Novas",
  "transporte": "Ônibus Executivo",
  "preco": 850.00
}
```

---

## Estrutura do Projeto

- `lib/main.dart`: Telas da aplicação, modelo de dados e requisições HTTP (`GET`, `POST`, `PUT`, `DELETE`).
- `pubspec.yaml`: Configurações e dependências do projeto Flutter (`http`).
- `test/widget_test.dart`: Testes automatizados de widget da tela principal.