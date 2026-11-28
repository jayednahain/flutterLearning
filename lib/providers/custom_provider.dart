typedef Listener<T> = void Function(T newValue);


class MyStateProvider<T>{
  late T _state;

  // final List<void Function(T)> _listeners = [];
  final List<Listener<T>> _listeners = [];
  final T Function() createFn;

  MyStateProvider(this.createFn) {
    _state = createFn();
  }

  T get state => _state;

}