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

# what does this line mean
## final sliderProvider = NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);

# Understanding `NotifierProvider<AppStateNotifier, AppState>`

এই একটি লাইনের মধ্যে Riverpod-কে তিনটি গুরুত্বপূর্ণ বিষয় জানানো হচ্ছে:

```dart
final sliderProvider =
    NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);
```

## 1. `NotifierProvider<AppStateNotifier, AppState>` — দুটি Type বলে দেওয়া

এখানে Angle Brackets (`<...>`) এর ভেতরে দুটি Type লিখে Riverpod-কে পরিষ্কার পরিচয় দেওয়া হচ্ছে।

- **প্রথম Type (`AppStateNotifier`): Controller / Manager কে?**

  এটি হলো সেই Class, যার ভেতরে `setSlider()`, `toggleShowPassword()` ইত্যাদি State পরিবর্তন করার Method থাকে।

  এটি Access করতে লিখবে:

  ```dart
  ref.read(sliderProvider.notifier);
  ```

- **দ্বিতীয় Type (`AppState`): আসল State-এর Type কী?**

  এটি হলো তোমার আসল Data Class, যার ভেতরে `slider`, `showPassword` ইত্যাদি State থাকে।

  এটি Access করতে লিখবে:

  ```dart
  ref.watch(sliderProvider);
  ```

**সহজভাবে মনে রাখো:**

| Type | কী বোঝায়? | কী পাওয়া যায়? |
|---|---|---|
| `AppStateNotifier` | Controller / Manager | Methods |
| `AppState` | State / Data | Actual Data |

## 2. `AppStateNotifier.new` — তৈরি করার Formula দেওয়া

এটি Dart-এর **Constructor Tear-off** Syntax।

```dart
AppStateNotifier.new
```

এটি নিচের কোডের সমান:

```dart
() => AppStateNotifier()
```

অর্থাৎ, দুটোই `AppStateNotifier` তৈরি করার Function Reference দেয়।

**কেন সরাসরি `AppStateNotifier()` না লিখে `AppStateNotifier.new` লেখা হয়?**

কারণ দুটির কাজ আলাদা:

- `AppStateNotifier()` লিখলে সঙ্গে সঙ্গে Constructor Call হয় এবং Object তৈরি হয়।
- `AppStateNotifier.new` লিখলে Constructor-কে Call না করে তার Reference দেওয়া হয়।

Riverpod এই Constructor Reference ব্যবহার করে প্রয়োজনের সময় Notifier তৈরি করে।

এটিকে বলা হয় **Lazy Initialization**।

### কখন Notifier তৈরি হয়?

যখন প্রথমবার কোনো Widget Provider-এর State access বা listen করে, তখন Riverpod প্রয়োজন অনুযায়ী Notifier তৈরি করে এবং তার `build()` Method Call করে।

উদাহরণ:

```dart
final appState = ref.watch(sliderProvider);
```

এই প্রথম `watch` করার সময় সাধারণত Flow হবে:

1. Riverpod `AppStateNotifier` তৈরি করবে।
2. `AppStateNotifier`-এর `build()` Call করবে।
3. `build()` যে `AppState` Return করবে, সেটি Initial State হবে।
4. UI সেই State পাবে।

**মনে রাখবে:** `AppStateNotifier.new` হলো তৈরির Formula, আর Riverpod ঠিক করে কখন সেটি ব্যবহার করবে।

## 3. `final sliderProvider = ...` — Global Reference তৈরি

```dart
final sliderProvider =
    NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);
```

এটি একটি Global Final Variable।

এটিকে একটি **ঠিকানা বা Reference** হিসেবে ভাবতে পারো।

- অ্যাপের বিভিন্ন File থেকে `sliderProvider` Import করে Access করা যায়।
- `ref` এই Provider-এর মাধ্যমে সংশ্লিষ্ট Notifier এবং State Access করতে পারে।
- State পরিবর্তন হলেও `sliderProvider` Variable নিজে পরিবর্তন হয় না।
- কারণ এটি `final` দিয়ে Declare করা হয়েছে।

**গুরুত্বপূর্ণ:** `final` হওয়ার অর্থ Provider-এর State অপরিবর্তনীয় নয়। শুধু `sliderProvider` Variable-টিকে অন্য কোনো Value দিয়ে Reassign করা যাবে না।

## 4. পুরো বিষয়টি এক নজরে

| Code | কাজ |
|---|---|
| `NotifierProvider` | Provider তৈরি করে |
| `AppStateNotifier` | State পরিবর্তনের Logic নিয়ন্ত্রণ করে |
| `AppState` | State-এর Data Type নির্ধারণ করে |
| `AppStateNotifier.new` | Notifier তৈরির Constructor Reference দেয় |
| `sliderProvider` | Provider-এর Global Reference |
| `ref.watch()` | State Listen করে এবং পরিবর্তনে Widget Rebuild করে |
| `ref.read()` | Listen না করে State বা Notifier Access করে |

## 5. এক লাইনে পুরো বিষয়টির সারসংক্ষেপ

এই লাইনটি Riverpod-কে বলছে:

> "একটি Provider (`sliderProvider`) তৈরি করো, যেটি `AppState` Type-এর Data বহন করবে, `AppStateNotifier` দিয়ে নিয়ন্ত্রিত হবে এবং প্রয়োজন হলে `AppStateNotifier.new` ব্যবহার করে Notifier তৈরি করবে।"

### Final Mental Model

- **AppState** = কী Data থাকবে?
- **AppStateNotifier** = Data কীভাবে পরিবর্তন হবে?
- **AppStateNotifier.new** = Notifier কীভাবে তৈরি হবে?
- **NotifierProvider** = Notifier ও State-কে Provider হিসেবে প্রকাশ করবে।
- **sliderProvider** = Provider-এর Reference, যেটি UI থেকে Access করা হবে।


## dont understand this line
ভেতরের স্টেট বদলালেও এই sliderProvider ভেরিয়েবলটি নিজে কখনো বদলায় না (final), সে সবসময় একই ঠিকানা হয়ে থাকে।

### explain
# Understanding `final sliderProvider` — স্থায়ী ঠিকানা বনাম পরিবর্তনশীল State

## বাস্তব উদাহরণ: বাড়ির ঠিকানা বনাম বাড়ির ভেতরের অবস্থা

ধরো, তোমার বাড়ির ঠিকানা হলো:

**"বাসা নং ১০, রোড ৫, ধানমন্ডি"**

এবার বিষয়টি দুটি ভাগে চিন্তা করো।

### 1. ঠিকানা (`sliderProvider`)

- এই ঠিকানাটি সবসময় একই থাকে।
- আজ থেকে ৫ বছর পরেও কেউ তোমাকে খুঁজতে চাইলে এই একই ঠিকানায় আসবে।
- ঠিকানা পরিবর্তন না করেও বাড়ির ভেতরের অনেক কিছু পরিবর্তন করা যায়।

এটাই `final sliderProvider`-এর ধারণা।

### 2. বাড়ির ভেতরের অবস্থা (`AppState` / `state`)

ধরো:

- আজ বাড়িতে ২ জন মানুষ আছে (`slider = 0.5`)।
- কাল নতুন অতিথি এলো (`slider = 0.8`)।
- পরের দিন আবার সংখ্যা পরিবর্তন হলো (`slider = 0.9`)।

অর্থাৎ, **বাড়ির ভেতরের Data বা State প্রতিনিয়ত পরিবর্তন হচ্ছে, কিন্তু বাড়ির ঠিকানা একই থাকছে।**

## এবার কোডের সাথে মিলিয়ে দেখো

```dart
final sliderProvider =
    NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);
```

এখানে নতুনদের মনে একটি সাধারণ প্রশ্ন আসে:

*"Variable-এর সামনে `final` লেখা আছে! তাহলে Slider টানলে এর ভেতরের Value পরিবর্তন হচ্ছে কীভাবে?"*

### উত্তরটা হলো:

**1. `final` দেওয়া হয়েছে `sliderProvider`-এর ওপর।**

```dart
final sliderProvider = ...;
```

এর মানে তুমি পরে লিখতে পারবে না:

```dart
sliderProvider = anotherProvider; // Not allowed
```

অর্থাৎ, `sliderProvider` Variable-টিকে অন্য কোনো Provider দিয়ে Reassign করা যাবে না।

**2. `sliderProvider` নিজে কোনো `double` বা `bool Value` নয়।**

এটি হলো একটি Provider Reference, যার মাধ্যমে Riverpod সংশ্লিষ্ট Notifier এবং State Access করতে পারে।

**3. Provider-এর State পরিবর্তন হলেও Provider Variable পরিবর্তন হয় না।**

যেমন:

```dart
ref.read(sliderProvider.notifier).setSlider(0.9);

ref.read(sliderProvider.notifier).toggleShowPassword();
```

এখানে Notifier-এর মাধ্যমে State পরিবর্তন হচ্ছে।

কিন্তু `sliderProvider` আগের মতোই একই Provider Reference হিসেবে থাকছে।

**4. UI একই Provider থেকে নতুন State পায়।**

```dart
final appState = ref.watch(sliderProvider);
```

State পরিবর্তন হলে Riverpod Listener-দের notify করে এবং সংশ্লিষ্ট Widget rebuild হয়।

অর্থাৎ, UI একই Provider-এর মাধ্যমে Updated State পেতে পারে।

## এক নজরে পার্থক্য

| বিষয় | কী পরিবর্তন হয়? |
|---|---|
| `sliderProvider` | অপরিবর্তিত থাকে |
| `AppState` | পরিবর্তন হতে পারে |
| `state` | নতুন Value পেতে পারে |
| `ref.watch()` | Updated State পায় এবং Widget rebuild করে |

## Final Takeaway

> **`sliderProvider` হলো স্থায়ী ঠিকানা (তাই `final`), আর `AppState` হলো সেই Provider-এর মাধ্যমে পাওয়া পরিবর্তনশীল Data।**

মনে রাখবে:

**Final Provider ≠ Immutable State**

`final` Variable-এর Reference পরিবর্তন হতে বাধা দেয়, কিন্তু সেই Provider-এর State পরিবর্তন হতে বাধা দেয় না।