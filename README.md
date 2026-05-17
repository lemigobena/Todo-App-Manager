# Todo Management App

A Flutter mobile application that allows users to manage tasks through CRUD operations using a REST API.

## Overview

This project demonstrates a scalable Flutter application using:

- **Clean Architecture**: Separates code into Core, Data, Business Logic, and Presentation layers.
- **Bloc State Management**: Uses `flutter_bloc` for handling states and events.
- **Dio Networking**: Uses `dio` for robust API communication.
- **DummyJSON API**: Integrates with `https://dummyjson.com/todos` for CRUD operations.

## Features

- **Display Todos**: Fetch and list tasks from the API.
- **Add Todo**: Create new tasks with form validation.
- **Update Todo**: Edit task titles and toggle completion status.
- **Delete Todo**: Remove tasks with confirmation dialogues.
- **Mark Completed**: Toggle completion status with immediate UI updates.
- **Loading & Error Handling**: Comprehensive state management including pull-to-refresh and retry buttons.

## Technologies Used

- Flutter SDK
- Dart
- `flutter_bloc`
- `dio`
- `equatable`

## Installation

1. Clone the repository.
2. Run `flutter pub get` to install dependencies.
3. Run `flutter run` to launch the app on your connected device or emulator.

## API Documentation

Base URL: `https://dummyjson.com`

- Get Todos: `GET /todos`
- Add Todo: `POST /todos/add`
- Update Todo: `PUT /todos/{id}`
- Delete Todo: `DELETE /todos/{id}`

_Note: DummyJSON's POST/PUT/DELETE endpoints simulate actions and return successful responses with mocked data but do not actually modify the database on the server._

## Architecture Flow

```
UI Action -> Bloc Event -> Repository -> Dio API Request -> Bloc State Update -> UI Rebuild
```

## Screenshots

|                     Loading Page                     |                     Get All Todos                     |
| :--------------------------------------------------: | :---------------------------------------------------: |
| <img src="Screenshots/Loading_Page.png" width="300"> | <img src="Screenshots/Get_All_Todos.png" width="300"> |

|                     Create Todo                     |                     Edit Todo                     |
| :-------------------------------------------------: | :-----------------------------------------------: |
| <img src="Screenshots/Create_Todo.png" width="300"> | <img src="Screenshots/Edit_Todo.png" width="300"> |

|                     Delete Todo                     |
| :-------------------------------------------------: |
| <img src="Screenshots/Delete_Todo.png" width="300"> |
