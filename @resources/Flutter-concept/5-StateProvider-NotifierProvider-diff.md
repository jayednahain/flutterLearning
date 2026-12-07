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