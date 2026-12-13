"""Writes live_templates/{BLoC,Freezed}.xml. Edit templates here, then run:
python3 tool/live_templates.py --install
"""
import re
import sys
from pathlib import Path
from xml.sax.saxutils import escape

# Variables: name -> (expression, default value). A literal dollar is $$.
BASE = 'capitalize(underscoresToCamelCase(fileNameWithoutExtension()))'
NAME = ('regularExpression(%s, "(Bloc|Cubit|Event|State|Page|Test)$", "")' % BASE, '')
FILE = ('regularExpression(fileNameWithoutExtension(), "_(bloc|cubit|event|state|page|test)$", "")', '')
CLASS = (BASE, '')
ASK = ('', '')

BLOC = {
    'blocf': ('Bloc with Freezed events and state (x_bloc.dart)', 'DART_TOPLEVEL', {'FILE': FILE, 'NAME': NAME}, '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part '$FILE$_bloc.freezed.dart';
part '$FILE$_event.dart';
part '$FILE$_state.dart';

class $NAME$Bloc extends Bloc<$NAME$Event, $NAME$State> {
  $NAME$Bloc() : super(const $NAME$State.initial()) {
    on<$NAME$Started>(_onStarted);
  }

  Future<void> _onStarted(
    $NAME$Started event,
    Emitter<$NAME$State> emit,
  ) async {
    emit(const $NAME$State.loading());
    try {
      $END$
      emit(const $NAME$State.success());
    } on Exception catch (e) {
      emit($NAME$State.failure(e.toString()));
    }
  }
}
'''),
    'blocev': ('Freezed events (x_event.dart)', 'DART_TOPLEVEL', {'FILE': FILE, 'NAME': NAME}, '''
part of '$FILE$_bloc.dart';

@freezed
sealed class $NAME$Event with _$$$NAME$Event {
  const factory $NAME$Event.started() = $NAME$Started;$END$
}
'''),
    'blocst': ('Freezed state (x_state.dart)', 'DART_TOPLEVEL', {'FILE': FILE, 'NAME': NAME}, '''
part of '$FILE$_bloc.dart';

@freezed
sealed class $NAME$State with _$$$NAME$State {
  const factory $NAME$State.initial() = $NAME$Initial;
  const factory $NAME$State.loading() = $NAME$Loading;
  const factory $NAME$State.success() = $NAME$Success;
  const factory $NAME$State.failure(String message) = $NAME$Failure;$END$
}
'''),
    'blocon': ('on<Event> handler method', 'DART', {'EVENT': ASK, 'STATE': ASK}, '''
Future<void> _on$EVENT$($EVENT$ event, Emitter<$STATE$> emit) async {
  $END$
}
'''),
    'cubitf': ('Cubit with Freezed state (x_cubit.dart)', 'DART_TOPLEVEL', {'FILE': FILE, 'NAME': NAME}, '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part '$FILE$_cubit.freezed.dart';

@freezed
abstract class $NAME$State with _$$$NAME$State {
  const factory $NAME$State({@Default(false) bool isLoading}) = _$NAME$State;
}

class $NAME$Cubit extends Cubit<$NAME$State> {
  $NAME$Cubit() : super(const $NAME$State());$END$
}
'''),
    'blocpage': ('Page with BlocProvider and a view', 'DART_TOPLEVEL', {'NAME': NAME}, '''
class $NAME$Page extends StatelessWidget {
  const $NAME$Page({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<$NAME$Bloc>()..add(const $NAME$Event.started()),
      child: const _$NAME$View(),
    );
  }
}

class _$NAME$View extends StatelessWidget {
  const _$NAME$View();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('$NAME$')),
      body: BlocBuilder<$NAME$Bloc, $NAME$State>(
        builder: (context, state) => switch (state) {
          $NAME$Initial() || $NAME$Loading() => const Center(
            child: CircularProgressIndicator(),
          ),
          $NAME$Success() => const SizedBox.shrink(),
          $NAME$Failure(:final message) => Center(child: Text(message)),
        },
      ),
    );
  }
}
'''),
    'blocb': ('BlocBuilder', 'DART', {'BLOC': ASK, 'STATE': ASK}, '''
BlocBuilder<$BLOC$, $STATE$>(
  builder: (context, state) {
    return $END$;
  },
)'''),
    'blocl': ('BlocListener', 'DART', {'BLOC': ASK, 'STATE': ASK, 'CHILD': ASK}, '''
BlocListener<$BLOC$, $STATE$>(
  listener: (context, state) {
    $END$
  },
  child: $CHILD$,
)'''),
    'blocc': ('BlocConsumer', 'DART', {'BLOC': ASK, 'STATE': ASK}, '''
BlocConsumer<$BLOC$, $STATE$>(
  listener: (context, state) {},
  builder: (context, state) {
    return $END$;
  },
)'''),
    'blocsel': ('BlocSelector', 'DART', {'BLOC': ASK, 'STATE': ASK, 'VALUE': ASK}, '''
BlocSelector<$BLOC$, $STATE$, $VALUE$>(
  selector: (state) => $END$,
  builder: (context, value) {
    return const SizedBox.shrink();
  },
)'''),
    'blocadd': ('context.read<Bloc>().add()', 'DART_STATEMENT', {'BLOC': ASK, 'EVENT': ASK}, '''
context.read<$BLOC$>().add(const $EVENT$());$END$'''),
    'bloctestf': ('blocTest', 'DART_STATEMENT', {'NAME': ASK}, '''
blocTest<$NAME$Bloc, $NAME$State>(
  'emits loading then success',
  build: () => $NAME$Bloc(),
  act: (bloc) => bloc.add(const $NAME$Event.started()),
  expect: () => const [$NAME$State.loading(), $NAME$State.success()],
);$END$'''),
}

FREEZED = {
    'fdata': ('Freezed model with JSON', 'DART_TOPLEVEL', {'FILE': ('fileNameWithoutExtension()', ''), 'NAME': CLASS}, '''
import 'package:freezed_annotation/freezed_annotation.dart';

part '$FILE$.freezed.dart';
part '$FILE$.g.dart';

@freezed
abstract class $NAME$ with _$$$NAME$ {
  const factory $NAME$({
    required String id,$END$
  }) = _$NAME$;

  factory $NAME$.fromJson(Map<String, dynamic> json) =>
      _$$$NAME$FromJson(json);
}
'''),
    'fclass': ('Freezed class without JSON', 'DART_TOPLEVEL', {'FILE': ('fileNameWithoutExtension()', ''), 'NAME': CLASS}, '''
import 'package:freezed_annotation/freezed_annotation.dart';

part '$FILE$.freezed.dart';

@freezed
abstract class $NAME$ with _$$$NAME$ {
  const factory $NAME$({
    required String id,$END$
  }) = _$NAME$;
}
'''),
    'funion': ('Freezed sealed union', 'DART_TOPLEVEL', {'NAME': ASK, 'FIRST': ASK, 'SECOND': ASK}, '''
@freezed
sealed class $NAME$ with _$$$NAME$ {
  const factory $NAME$.$FIRST$() = $NAME$$FIRSTCLASS$;
  const factory $NAME$.$SECOND$() = $NAME$$SECONDCLASS$;$END$
}
'''),
    'fpart': ('part directives for Freezed and JSON', 'DART_TOPLEVEL', {'FILE': ('fileNameWithoutExtension()', '')}, '''
part '$FILE$.freezed.dart';
part '$FILE$.g.dart';$END$'''),
}
FREEZED['funion'][2].update({
    'FIRSTCLASS': ('capitalize(FIRST)', ''),
    'SECONDCLASS': ('capitalize(SECOND)', ''),
})
GROUPS = {'BLoC': BLOC, 'Freezed': FREEZED}


def attr(text):
    return escape(text, {'"': '&quot;', '\n': '&#10;'})


def xml(group, templates):
    out = ['<templateSet group="%s">' % group]
    for key, (description, context, variables, body) in templates.items():
        body = body.removeprefix('\n')
        out.append('  <template name="%s" value="%s" description="%s" toReformat="true" toShortenFQNames="true">'
                   % (key, attr(body), attr(description)))
        for name, (expression, default) in variables.items():
            stop = 'false' if name in ('FIRSTCLASS', 'SECONDCLASS') else 'true'
            out.append('    <variable name="%s" expression="%s" defaultValue="%s" alwaysStopAt="%s" />'
                       % (name, attr(expression), attr(default), stop))
        out += ['    <context>', '      <option name="%s" value="true" />' % context,
                '    </context>', '  </template>']
    return '\n'.join(out + ['</templateSet>']) + '\n'


def main():
    root = Path(__file__).resolve().parent.parent
    targets = [root / 'live_templates']
    if '--install' in sys.argv:
        configs = (Path.home() / 'Library/Application Support/Google').glob('AndroidStudio*')
        newest = max(configs, key=lambda p: [int(n) for n in re.findall(r'\d+', p.name)])
        targets.append(newest / 'templates')
    for target in targets:
        target.mkdir(exist_ok=True)
        for group, templates in GROUPS.items():
            path = target / (group + '.xml')
            path.write_text(xml(group, templates))
            print(path)


if __name__ == '__main__':
    main()
