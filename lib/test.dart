//
//
// class SimCard {
//   final String operatorName;
//   SimCard(this.operatorName);
//
//   void connect(){
//     print('${operatorName} HAS connected');
//   }
// }
//
// SimCard createSimCard(){
//   return SimCard("");
// }
//
// class Phone {
//   final SimCard sim;
//   Phone(this.sim);
//
//   void call(){
//     print("phone calling");
//     sim.connect();
//   }
//
// }
//
//
// void main() {
//   final gpOperator = SimCard("GrameenPhone");
//   final myPhone = Phone(gpOperator);
//   myPhone.call();
// }

// class SimCard {
//   final String operatorName;
//   SimCard(this.operatorName);
// }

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
