# Bloc: від події до екрана

Суцільна стрілка - синхронний виклик. Пунктирна з відкритим кінцем - асинхронна доставка.

```mermaid
sequenceDiagram
    autonumber
    participant U as UI (кнопка)
    participant Q as stream подій
    participant H as обробник on Incremented
    participant S as stream станів
    participant B as BlocBuilder

    Note over Q,H: підписка on створюється синхронно в конструкторі
    U->>Q: bloc.add(Incremented())
    Q-->>U: add() повернувся, state ще 0
    Note over U,B: асинхронна межа 1
    Q--)H: подія Incremented
    activate H
    Note over H: тут можуть бути await (мережа, база)
    H->>H: emit(state + 1), onTransition, onChange, state = 1
    H->>S: add(1), лише кладе в чергу
    deactivate H
    Note over U,B: асинхронна межа 2
    S--)B: новий стан 1
    B->>B: setState()
    B-->>U: перемальовка на наступному кадрі
```

## Код

```dart
sealed class CounterEvent {}

final class Incremented extends CounterEvent {}

class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0) {
    on<Incremented>((event, emit) {
      print('3 handler: start');
      emit(state + 1);
    });
  }
}
```

Виклик:

```dart
bloc.stream.listen((s) => print('4 listener: $s'));
print('1 add');
bloc.add(Incremented());
print('2 after add, state = ${bloc.state}');
```

Вивід (bloc 9.2.3):

```
1 add
2 after add, state = 0
3 handler: start
4 listener: 1
```

## Пастка: старий стан через await

Без `transformer` обробники працюють паралельно.

```mermaid
sequenceDiagram
    participant U as Користувач
    participant R as обробник звірки
    participant P as обробник умов
    participant St as state

    R->>St: current = state (умови не прийняті)
    R->>R: await запит
    U->>P: ставить галочку
    P->>St: emit(умови прийняті)
    R->>St: emit(current, умови не прийняті)
    Note over St: галочка зникла
```

Виправлення: читати `state` після `await`.

## Що сказати на співбесіді

`add` only puts the event into a stream. The handler runs later. After an `await`, I read `state` again.
