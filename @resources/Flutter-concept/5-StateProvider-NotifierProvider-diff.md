# Riverpod: StateProvider vs NotifierProvider

দুইটাই state manage করে। মূল পার্থক্য হলো **state পরিবর্তন করার logic কোথায় থাকবে।**

## 1. StateProvider

**Logic থাকে UI-তে।**

```dart
final counterProvider = StateProvider<int>((ref) => 0);
```

UI থেকে সরাসরি state পরিবর্তন করা যায়:

```dart
ref.read(counterProvider.notifier).state++;
```

**কখন ব্যবহার করবে:**
- সাধারণ value যেমন `int`, `bool`, `String`।
- Filter এবং sorting options।
- ছোটখাটো state, যেখানে বেশি logic নেই।

অর্থাৎ, যেখান থেকে provider access করা হবে, সেখান থেকেই সরাসরি state পরিবর্তন করা যাবে।

## 2. NotifierProvider

**Logic থাকে Notifier class-এর ভেতরে।**

```dart
class CounterNotifier extends Notifier<int> {
  @override
  int build() => 0; // Initial value

  void increment() => state++;

  void reset() => state = 0;
}
```

Provider তৈরি করা:

```dart
final counterProvider =
    NotifierProvider<CounterNotifier, int>(CounterNotifier.new);
```

UI থেকে শুধু method call করে state পরিবর্তন করা হয়:

```dart
ref.read(counterProvider.notifier).increment();
```

**কখন ব্যবহার করবে:**
- Complex state management।
- একাধিক business logic method থাকলে।
- Application-wide state manage করতে।
- সব state-changing logic এক জায়গায় রাখতে চাইলে।

এখানে UI-কে জানতে হয় না state কীভাবে পরিবর্তন হচ্ছে। UI শুধু প্রয়োজনীয় method call করে।

## 3. মূল পার্থক্য

| বিষয় | StateProvider | NotifierProvider |
|---|---|---|
| Logic কোথায় থাকে | UI-তে | Notifier class-এ |
| কিসের জন্য | সাধারণ value | Complex state + logic |
| State পরিবর্তন | সরাসরি `.state` ব্যবহার করে | Method call করে |
| Code organization | Logic বিভিন্ন জায়গায় থাকতে পারে | সব logic এক জায়গায় থাকে |
| Maintainability | ছোট state-এর জন্য ভালো | বড় state-এর জন্য ভালো |

## 4. Riverpod 3-এ কী পরিবর্তন এসেছে?

**Riverpod 3-এ `StateProvider`-কে Legacy API হিসেবে বিবেচনা করা হয়েছে।**

এটি ব্যবহার করতে হলে নিচের import করতে হবে:

```dart
import 'package:flutter_riverpod/legacy.dart';
```

তাই নতুন project-এ state management implement করার জন্য `NotifierProvider` ব্যবহার করাই ভালো।

## 5. Final Recommendation

- **StateProvider:** সাধারণ state, যেখানে খুব বেশি logic নেই।
- **NotifierProvider:** যখন state পরিবর্তনের সঙ্গে business logic বা একাধিক method জড়িত থাকে।
- **Best Practice:** UI clean রাখতে state-changing logic Notifier class-এর ভেতরে রাখো।

### সহজে মনে রাখার উপায়

> **StateProvider** = UI নিজেই state পরিবর্তন করে।
>
> **NotifierProvider** = Notifier state পরিবর্তন করে, UI শুধু method call করে।

# example -2 

```dart
class AppState {
  final double slider;
  final bool showPassword;
  AppState({required this.slider, required this.showPassword});

  AppState copyWith({
    double? slider,
    bool? showPassword
  }) {
    return AppState(slider: slider ?? this.slider, showPassword: showPassword ?? this.showPassword);
  }

}

// slider_provider.dart
class AppStateNotifier extends Notifier<AppState> {
    //That <AppState> tells Riverpod the state type. Then:
  @override
  AppState build() => AppState(slider: .5, showPassword: true);

  // use this for common use
  void updateState({double? slider, bool? showPassword}) {
    state = state.copyWith(slider: slider, showPassword: showPassword);
  }

  void setSlider(double value) {
    state = state.copyWith(slider: value);
  }

  void toggleShowPassword() {
    state = state.copyWith(showPassword: !state.showPassword);
  }
}

final sliderProvider = NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);
```
# examplain example -2
# Understanding `Notifier<AppState>` in Riverpod

## 1. What is `Notifier<AppState>`?

Both come from `Notifier<AppState>` — অর্থাৎ, যে class-টি তুমি extend করছো।

```dart
class AppStateNotifier extends Notifier<AppState> {
```

এখানে `<AppState>` Riverpod-কে বলে দেয় যে এই Notifier-এর state-এর type হবে `AppState`।

অর্থাৎ, `state` একটি `AppState` object হবে।

## 2. What is `build()`?

```dart
@override
AppState build() {
  return AppState();
}
```

- `build()` Riverpod নিজে call করে।
- Provider-কে প্রথমবার কেউ watch করলে এটি call হয়।
- এটি যে value return করে, সেটাই initial state হিসেবে সেট হয়।
- `@override` ব্যবহার করা হয়েছে কারণ `build()` parent class `Notifier<T>` থেকে এসেছে।

**মনে রাখবে:** `build()` তোমার নিজের তৈরি কোনো method নয়। তুমি parent class-এর method override করে নিজের initialization logic দিচ্ছো।

## 3. Where does `state` come from?

তুমি `state` আলাদাভাবে declare করোনি, কারণ এটি parent class `Notifier<T>`-এর মধ্যেই আগে থেকে declared আছে।

ধারণাগতভাবে `Notifier<T>`-এর structure এমন:

```dart
abstract class Notifier<T> {
  T get state;

  set state(T value); // Setting this notifies listeners

  T build();
}
```

এখানে:
- `T` হলো generic type।
- `T`-এর জায়গায় তোমার ক্ষেত্রে `AppState` বসবে।
- `state` হলো inherited property।
- `state = ...` করলে নতুন state set হয় এবং listeners-দের notify করা হয়।

## 4. Is `state = ...` a normal assignment?

না, এটি শুধু সাধারণ variable assignment নয়।

```dart
state = AppState();
```

এখানে `state`-এর setter call হয়।

এই setter নতুন state set করার পাশাপাশি provider-এর listeners-দের notify করে, ফলে UI প্রয়োজন অনুযায়ী rebuild হয়।

## 5. How to understand it visually?

```dart
class AppStateNotifier extends Notifier<AppState> {

  @override
  AppState build() {
    return AppState(); // Initial state
  }

  void updateState() {
    state = AppState(); // Update state + notify listeners
  }
}
```

এখানে:

| Code | কাজ |
|---|---|
| `Notifier<AppState>` | State-এর type নির্ধারণ করে |
| `build()` | Initial state return করে |
| `state` | Parent class থেকে পাওয়া property |
| `state = ...` | নতুন state set করে এবং listeners notify করে |
| `@override` | Parent class-এর method override করে |

**Pro Tip:** Android Studio / VS Code-এ `Notifier`-এর ওপর Ctrl + Click (macOS-এ Cmd + Click) করলে parent class-এর source code দেখতে পারবে।

**মনে রাখবে:**

> `Notifier<AppState>` বলে দেয় state-এর type কী হবে।
>
> `build()` initial state তৈরি করে।
>
> `state` parent class থেকে আসে।
>
> `state = ...` শুধু value assign করে না, listeners-দেরও notify করে।

# state থাকে Notifier-এ, ভাগ হয় provider দিয়ে, পৌঁছায় ref দিয়ে।
## explain
# Riverpod Architecture: Notifier → Provider → Ref

এই একটি বাংলা বাক্যেই Riverpod-এর পুরো আর্কিটেকচার বোঝানো যায়:

> **State থাকে Notifier-এ, ভাগ হয় Provider দিয়ে, আর UI-তে পৌঁছায় Ref দিয়ে।**

তোমার কোডে (`AppStateNotifier`, `sliderProvider`, এবং `ref.watch`) এই তিনটি অংশের কাজ আলাদা।

## 1. State থাকে Notifier-এ (The Brain & Storage)

**অর্থ:** তোমার আসল ডেটা (`AppState`) এবং সেই ডেটা পরিবর্তন করার সব নিয়মকানুন (`setSlider`, `toggleShowPassword`) থাকে `AppStateNotifier` ক্লাসের ভেতরে।

```dart
class AppStateNotifier extends Notifier<AppState> {
  @override
  AppState build() {
    return AppState();
  }

  void setSlider(double value) {
    state = state.copyWith(sliderValue: value);
  }
}
```

**উদাহরণ:** এটি হলো একটি পানির ট্যাংক বা পাওয়ার স্টেশন, যেখানে আসল ডেটা থাকে এবং সেটি কীভাবে পরিবর্তন হবে তা নিয়ন্ত্রণ করা হয়।

## 2. ভাগ হয় Provider দিয়ে (The Global Distribution Channel)

**অর্থ:** `Notifier` ক্লাসটি একা থাকলে অ্যাপের অন্য স্ক্রিনগুলো সরাসরি তাকে access করতে পারত না।

তাই `NotifierProvider` ব্যবহার করে Notifier-কে অ্যাপের বিভিন্ন অংশের জন্য accessible করা হয়।

```dart
final sliderProvider =
    NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);
```

এখানে:
- `AppStateNotifier` হলো Notifier class।
- `AppState` হলো state-এর type।
- `sliderProvider` হলো সেই Notifier-কে access করার মাধ্যম।

**উদাহরণ:** এটি হলো রাস্তার নিচের মূল পানির পাইপলাইন বা বৈদ্যুতিক তার, যার মাধ্যমে পাওয়ার স্টেশনের সংযোগ পুরো শহরে পৌঁছে যায়।

## 3. পৌঁছায় Ref দিয়ে (The Receiver / Access Point)

**অর্থ:** Provider তৈরি থাকলেও UI-কে সেটি access করার জন্য `ref` ব্যবহার করতে হয়।

UI-তে মূলত দুইভাবে এটি ব্যবহার করা যায়:

**A. `ref.watch()` — State পাওয়া এবং পরিবর্তন হলে UI update করা**

```dart
final appState = ref.watch(sliderProvider);
```

- Provider-এর বর্তমান state পাও