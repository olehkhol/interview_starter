# Cubit: від натискання до екрана

Суцільна стрілка - синхронний виклик. Пунктирна з відкритим кінцем - асинхронна доставка.

```mermaid
sequenceDiagram
    autonumber
    participant U as UI (кнопка)
    participant C as CounterCubit
    participant S as stream
    participant B as BlocBuilder

    Note over B,C: при появі BlocBuilder одразу бере cubit.state
    U->>C: increment()
    activate C
    C->>C: emit(state + 1), state = 1 одразу
    C->>S: add(1), лише кладе в чергу
    C-->>U: increment() завершився
    deactivate C
    Note over U,B: асинхронна межа
    S--)B: новий стан 1
    B->>B: setState()
    B-->>U: перемальовка на наступному кадрі
```

## Код

```dart
class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);

  void increment() {
    print('2 increment: start');
    emit(state + 1);
    print('3 increment: end, state = $state');
  }
}
```

Виклик:

```dart
cubit.stream.listen((s) => print('5 listener: $s'));
print('1 call');
cubit.increment();
print('4 after call, state = ${cubit.state}');
```

Вивід (bloc 9.2.3):

```
1 call
2 increment: start
3 increment: end, state = 1
4 after call, state = 1
5 listener: 1
```

## Що сказати на співбесіді

`emit` changes `state` synchronously. The UI gets the new state later, through the stream.
