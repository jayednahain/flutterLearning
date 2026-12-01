```dart




class SimCard {
  final String operatorName;
  SimCard(this.operatorName);

  void connect(){
    print('${operatorName} HAS connected');
  }
}

class Phone {
  final SimCard sim;
  Phone(this.sim);

  void call(){
    print("phone calling");
    sim.connect();
  }

}


void main() {
  final gpOperator = SimCard("GrameenPhone");
  final myPhone = Phone(gpOperator);
  myPhone.call();
}

```
# Constructor 
```dart
void main(){
  String busService() {
    return 'Bus ঢাকা থেকে চট্টগ্রাম যাচ্ছে';
  }

  final busTrip = Transport(busService, "BUS");
  busTrip.startJourney();

  String getBusSpeed(){
    return "current speed 1000km";
  }
  final busSpeed = Transport(getBusSpeed, "BUS");
  busSpeed.currentSpeed();

  String truckService(){
    return "Truck jounery";
  }

  final truckTrip = Transport(truckService, "Truck");
  truckTrip.startJourney();


  final truckSpeed = Transport((){
    return "current speed 1000km";
  }, "Truck");
  truckSpeed.currentSpeed();

}

class Transport<T>{
  final T Function() driverWork;
  final String currentTransportName;
  Transport(this.driverWork, this.currentTransportName);

  void startJourney(){
    T result = driverWork();
    print('${currentTransportName} -- > যাত্রা শুরু: $result');
  }

  void currentSpeed(){
    T result = driverWork();
    print('${currentTransportName} current spped ${result}');

  }

}
```

1. তুমি আসলে কী করছো?
তুমি একটি Generic class (Transport<T>) তৈরি করেছো, যেটি বাইরে থেকে function গ্রহণ করে এবং সেই function প্রয়োজন অনুযায়ী execute করে।

তোমার Transport class নিজে জানে না, কী কাজ করবে। বাইরে থেকে function দেওয়া হচ্ছে।

এটাই তোমার code-এর মূল idea।

```dart
driverWork();
  print('${currentTransportName} -- > যাত্রা শুরু: $result');
}

```

এখানে:
```dart
driverWork();
```


তুমি বাইরে থেকে দেওয়া function-টি call করছো।

এটিই Callback — একটি function অন্য function/class-এর কাছে দেওয়া হচ্ছে, পরে সেটি call করা হচ্ছে।
4. Generic (T) কেন ব্যবহার করছো?
```dart
class Transport<T> {
  final T Function() driverWork;
}

```

এখানে T হলো return type-এর placeholder।

তোমার function যদি String return করে:
```dart
String busService() {
  return 'Bus ঢাকা থেকে চট্টগ্রাম যাচ্ছে';
}

```

তাহলে T হবে String।

অর্থাৎ:
```dart
T Function()```


এখানে T হলো function-এর return type, আর () মানে function কোনো parameter নিচ্ছে না।
5. Truck-এর ক্ষেত্রে কী হচ্ছে?
```dart 
final truckSpeed = Transport(() {
  return "current speed 1000km";
}, "Truck");```


এখানে তুমি আলাদা কোনো function-এর নাম না দিয়ে সরাসরি function লিখেছো।

এটিকে Anonymous Function বা Lambda Function বলে।

তোমার Transport class একইভাবে Bus এবং Truck — দুটোর function-ই গ্রহণ করছে।
