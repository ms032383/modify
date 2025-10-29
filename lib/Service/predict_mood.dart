
String predictMood({required int sleep , required int stresslevel , required int phy}){
  if(sleep>=7 && stresslevel<=3 && phy>=7){
    return "Good";
  }
  else if (sleep <= 4 || stresslevel >= 7) {
    return "Bad";
  } else {
    return "Neutral";
  }

}