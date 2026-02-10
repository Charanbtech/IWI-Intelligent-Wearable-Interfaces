import 'dart:math';

class GestureResult {
  final String gestureName;
  final double confidence;
  final bool isRecognized;

  GestureResult(this.gestureName, this.confidence, this.isRecognized);
}

class GestureProcessor {
  // Parsing sensor data string: "f1,f2,f3,f4,f5,ax,ay,az"
  static GestureResult processPacket(String packet) {
    try {
      final parts = packet.split(',');
      if (parts.length < 5) return GestureResult("Unknown", 0, false);

      // Parse Flex Sensors (0-100)
      List<double> flex = parts.take(5).map((e) => double.tryParse(e) ?? 0).toList();
      
      // Parse Accel (if available) - indices 5,6,7
      double ax = (parts.length > 5) ? double.tryParse(parts[5]) ?? 0 : 0;
      double ay = (parts.length > 6) ? double.tryParse(parts[6]) ?? 0 : 0;
      double az = (parts.length > 7) ? double.tryParse(parts[7]) ?? 0 : 0;

      return _classify(flex, ax, ay, az);
    } catch (e) {
      return GestureResult("Error", 0, false);
    }
  }

  static GestureResult _classify(List<double> flex, double ax, double ay, double az) {
    double avgFlex = flex.reduce((a, b) => a + b) / flex.length;
    
    // 1. CHECK FOR "HELLO" (Open Hand)
    // All fingers extended (High flex values > 70)
    if (flex.every((f) => f > 70)) {
       // Confidence calculation: How close to 100 is the avg?
       double conf = min(100.0, ((avgFlex - 70) / 30) * 100); 
       return GestureResult("HELLO", conf, true);
    }

    // 2. CHECK FOR CLOSED FIST (Potential for YES/NO)
    if (flex.every((f) => f < 30)) {
       // Check Orientation for YES/NO
       
       // Pitch UP/DOWN -> YES (Ay is large negative or positive, ignoring gravity base)
       // Simple logic: if Ay < -5 (Titling forward)
       if (ay < -4.0) {
         return GestureResult("YES", 90, true);
       }
       
       // Yaw/Roll LEFT/RIGHT -> NO (Ax is large)
       if (ax.abs() > 5.0) {
         return GestureResult("NO", 85, true);
       }
       
       // Just a fist otherwise
       return GestureResult("FIST", 80, true); // Or ignore
    }

    // 3. CHECK FOR SOS (Specific Pattern - e.g., Index & Middle Open, others closed)
    // Index(1) & Middle(2) > 80, others < 30
    // flex indices 0,1,2,3,4 -> Thumb, Index, Middle, Ring, Pinky
    // Assuming mapping: 0=Thumb, 1=Index, ...
    if (flex[1] > 70 && flex[2] > 70 && flex[3] < 30 && flex[4] < 30) {
      return GestureResult("SOS", 95, true);
    }
    
    // 4. CHECK FOR THANK YOU (Hand to chin movement - approximated by specific Accel + Open hand)
    // Hard to detect without sequence, but let's assume specific flex pattern
    // e.g., Flat hand brought down - for now, just map specific Open Hand variation
    
    return GestureResult("Listening...", 0, false);
  }
}
