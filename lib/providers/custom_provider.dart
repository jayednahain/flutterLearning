typedef Listener<T> = void Function(T newValue);
typedef OnUpdate<T> = void Function(T newValue);

class MyStateProvider<T>{
  late T _state;

  // final List<void Function(T)> _listeners = [];
  final List<Listener<T>> _listeners = [];
  final T Function() createFn;

  MyStateProvider(this.createFn) {
    _state = createFn();
  }

  T get state => _state;

  set state(T newValue){
    _state = newValue;
    for (var listener in _listeners){
      listener(_state);
    }
  }

  void watch(OnUpdate<T> onUpdate){
    _listeners.add(onUpdate);
    onUpdate(_state);
  }
  void unwatch(OnUpdate<T> onUpdate) {
    _listeners.remove(onUpdate);
  }
}