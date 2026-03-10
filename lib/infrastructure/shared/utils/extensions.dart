extension SumExtension   on Iterable<num>{

  num get sum {
    num result = 0;
    for (var value in this) {
      result += value;
    }
    return result;
  }

}