import 'package:flutter/material.dart';
import 'package:calculator/button_values.dart';

class Calculatordesign extends StatefulWidget {
  const Calculatordesign({super.key});

  @override
  State<Calculatordesign> createState() => _CalculatordesignState();
}

//declare two operands and an operator as strings
//pass an empty string in them so we overwrite with user input
class _CalculatordesignState extends State<Calculatordesign> {
  String num1 = "";
  String operator = "";
  String num2 = "";
  bool isCalculated =
      false; // NEW: Track if calculation is complete to hide operator

  @override
  Widget build(BuildContext context) {
    // NEW: Removed unused OutlineInputBorder to clean up code

    final screenSizeWidth = MediaQuery.of(context).size.width;
    final screenSizeHeight = MediaQuery.of(context).size.height;
// i used mediaquery for width and height seperately to determine how my widget will layout
//on the phone height and width. Understand the buttons will occupy the entire width and for the height it needs
//a specific amount of screen size and if you just use the full screen size of the device you get an overflow error
//cuz the widgets fill the whole screen and the output widget we declared won't fit
//// to solve this, define them seperately and give the height of the screen its own distance to cover by
    /// defining the screenheight seperately then creatng another variable to get a percentage of the screen height we need
    final screenSizeHeightPercentage = screenSizeHeight * 0.55;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            //output
            Expanded(
              child: SingleChildScrollView(
                reverse:
                    true, //makes the widget position at the bottom of the screen
                child: Container(
                  padding: const EdgeInsets.all(16),
                  alignment: AlignmentDirectional.bottomEnd,
                  child: Text(
                    isCalculated
                        ? num1
                        : "$num1$operator$num2".isEmpty
                            ? "0"
                            : "$num1$operator$num2",
// use string.isEmpty to check if the string is empty, if it is return 0
// NEW: Show only num1 after calculation to hide '='
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 60,
                    ),
                    textDirection: TextDirection.ltr,
                  ),
                ),
              ),
            ),

            //buttons
            Wrap(
              children: Btn.buttonValues
// Btn.buttonVales calls our class list in the button variable file
// notice we don't use [ ] inside the children because we want to return a list of list
//and children: [] is already a list of reject so we will get an error using []
// we use a map() to map through the list, it takes a lambda fxn, we use <widget> to
// tell the compiler we are passing a list of widgets
// we use .toList() to convert this list of widget to a list as children requires a list od widget
//we create the buildButton method and call it in the lambda fxn
                  .map<Widget>((value) => SizedBox(
//we need to make 0 to take the space of two bottons to fill out the extra space left in the last row]
// we wrap screen size with a tenary op
                        width: value == Btn.n0
                            ? screenSizeWidth / 2
//0 now takes the size of two buttons
// screenSizeWidth was divided by 2 in this case, 3 gives it 3 button alue space
                            : screenSizeWidth / 4,

                        // we can't use screensize only so we do screensize.width, same for height
// we divide by 4 so each row display 4 items horizontally for the width, 5 for height
                        height: screenSizeHeightPercentage /
                            5, // for this see the explanation at the declaration of screenSizeHeightPercentage
                        child: buildButton(value),
                      ))
//wrap buildButton with a sizedbox and use mediaquery to get the heighth and width
//of the screen for responsiveness
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  buildButton(value) {
/* text was wrapped with a center then inkwell widget. inkwell is like a hover, to show interactiveness
eg when a user taps on a button it shows a splash effect to signify it has been touched
mostly used wrapped around cards, listtile, buttons
inkwell has an on tap property to make buttons tapable
*/

//we then wrap inkwell with material so we can add editing features
//wrapped material with a padding

    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: Material(
//now we pass in the colous
          color: [Btn.del, Btn.clr].contains(
                  value) //first we pass in a list of elements we want to style
              ? Colors
                  .blueGrey //use .contains() to check if it has the value we are passing
              : [
                  Btn.per,
                  Btn.multiply,
                  Btn.divide,
                  Btn.subtract,
                  Btn.add,
                  Btn.calculate
                ].contains(value)
                  ? Colors.orange
                  : Colors.black,
//when you tap on a button after using inkwell you realise it the taps extends outside
//its border radius so to constraint that we use material clipbehaviour prop
          clipBehavior: Clip.hardEdge,
          shape: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.white),
//you will likely get an error if you try to use color prop inside shape without using a border radius
              borderRadius: BorderRadius.circular(100)),
          child: InkWell(
            onTap: () => onButtontap(
                value), //we pass in a function for when a button is tap
            // function is defined below
            child: Center(
                child: Text(
              value,
              style: const TextStyle(
                fontSize: 27,
              ),
            )),
          )),
    );
  }

  void onButtontap(String value) {
    // num1 + num2
// first we check if button clicked is not dot and the button clicked can't be
//converted to an integer, recall they are all strings. if a scenario returns
//null means wrong input hence correct input so we have num1
// NEW: Moved appendValue to else block to prevent appending Suppr, C, %, or =
    if (value == Btn.del) {
      delete();
      //we create the delete function below
      return;
    }

    if (value == Btn.clr) {
      clearAll(); //code below
      return;
    }

    if (value == Btn.calculate) {
      calculate(); //code below
      return;
    }

    if (value == Btn.per) {
      convertTopercent();
      return;
    }

    appendValue(value); //we created an appendValue function and called it here.
//using void while calling a function shows error
  }

//CALCULATE
  void calculate() {
//first we define rules to check if operators and operands are empty
    if (num1.isEmpty || operator.isEmpty || num2.isEmpty) return;

//now we create 3variables, a double variable for our result and two double
//variables for our num1 and num2, remember they are strings
    double number1;
    double number2;
    // NEW: Removed French comma handling as Btn.dot is now '.'
    try {
      number1 = double.parse(num1);
      number2 = double.parse(num2);
    } catch (e) {
      // NEW: Changed "Erreur" to "Error" for English
      setState(() {
        num1 = "Error";
        operator = "";
        num2 = "";
        isCalculated = true;
      });
      return;
    }
    double result = 0.0;
//we then create a switch statement for our calculations
// NEW: Added break to all cases to prevent fall-through
    switch (operator) {
      case Btn.add:
        result = number1 + number2;
        break;
      case Btn.subtract:
        result = number1 - number2;
        break;
      case Btn.multiply:
        result = number1 * number2;
        break;
      case Btn.divide:
        // NEW: Check for division by zero
        if (number2 == 0) {
          setState(() {
            num1 = "Error";
            operator = "";
            num2 = "";
            isCalculated = true;
          });
          return;
        }
        result = number1 / number2;
        break;
      default:
        return;
    }
//we now assign result to num1 in set state
    setState(() {
      // NEW: Display integer if result is whole number, else keep decimal
      if (result == result.truncateToDouble()) {
        num1 = result.truncate().toString();
      } else {
        num1 = result.toString();
      }
// remember we need to pass the result in a string so we interpolate
      // NEW: Removed French comma handling and .0 check as Btn.dot is now '.'
      if (num1.endsWith(".0"))
//here we check if num1 ends with .0, eg, 2.0, so for better UX we need to
//remove the .2 by using substring
      {
        num1 = num1.substring(0, num1.length - 2);
      }
//now we reset of op and num2 variable
      operator = "";
      num2 = "";
      isCalculated = true; // NEW: Set flag to show only result
    });
  }

  // DELETE one from last
  void delete() {
    // NEW: Reset isCalculated when deleting to restore normal display
    setState(() {
      if (num2.isNotEmpty) {
        num2 = num2.substring(0, num2.length - 1);
//if num2 is not empty, we do num2.substring, it takes parameter start and end
// so we say starting from index zero to string let, it should go to the last string
// and clear the last value
      } else if (operator.isNotEmpty) {
        operator = "";
      } else if (num1.isNotEmpty) {
        num1 = num1.substring(0, num1.length - 1);
      }
      isCalculated = false;
    });
  }

  // CONVERT TO PERCENTAGE
  void convertTopercent() {
    // NEW: Handle single number case (e.g., 50% → 0.5) and chained operations
    if (num1.isEmpty) return;

    if (num2.isNotEmpty && operator.isNotEmpty) {
//form of 2+2, calculate before conversion
//TO DO caculate.... now back, we call calculate function we just wrote to
//calculate the result, set to num1 then get the percentage and set to num1
      calculate();
    }
// if it skips the first statement, let us do if op is not empty eg 78+
// we just return.... remeber to print invalid input message
    if (operator.isNotEmpty) {
      //invalid input, cannot be converted
      // NEW: Changed "Erreur" to "Error" for English
      setState(() {
        num1 = "Error";
        operator = "";
        num2 = "";
        isCalculated = true;
      });
      return;
    }
//let us assign if it calculates
    double number;
    // NEW: Removed French comma handling as Btn.dot is now '.'
    try {
      number = double.parse(num1);
    } catch (e) {
      // NEW: Changed "Erreur" to "Error" for English
      setState(() {
        num1 = "Error";
        operator = "";
        num2 = "";
        isCalculated = true;
      });
      return;
    }
//we need to convert our result string to a double
    //when we calculate we will have our result as a number so we store it to num1
    // the ans becomes num1 and we can now take it another input for more calculation

//NOW to convert to percentage we set state
    setState(() {
      double result = number / 100;
      // NEW: Display integer if result is whole number, else keep decimal
      if (result == result.truncateToDouble()) {
        num1 = result.truncate().toString();
      } else {
        num1 = result.toString();
      }
/*We convert to a percentage here. we use interpolation to display our numbers inside the
string, convert and assign our result to num1
after the conversion is done, we need to assign operator and num2 to empty strings
*/
      operator = "";
      num2 = "";
      isCalculated = true; // NEW: Set flag to show only result
    });
  }

  // CLEAR ALL
  void clearAll() {
    //deletes everything, it worked without me doing it in setstate
    // but let me wrap it there
    setState(() {
      num1 = "";
      operator = "";
      num2 = "";
      isCalculated = false; // NEW: Reset flag
    });
  }

//APPEND value to last
  void appendValue(String value) {
    // NEW: Reset isCalculated when appending new input
    if (value != Btn.dot && int.tryParse(value) == null && value != Btn.n0) {
//check for op and num2
      if (operator.isNotEmpty && num2.isNotEmpty) //stating that already
// gives us num1 + num2
      {
//we left this so now we have to arrange it in a case when a user fills in the correct
//.input they can perform another calculation after
//eg they hav 45*67, when they enter an operator it calculates the result and
//permit them to enter another operator for further calculation
        calculate();
        // we assign the new operand ouf of this block of code
      }
      // NEW: Only set operator if num1 is not empty to prevent invalid state
      if (num1.isNotEmpty && num1 != "Error") {
        operator = value;
        isCalculated = false;
      }
    } //this line means when the calculation in the block above
//is finished, the get our answer and we assign it to num1, what we need next is another
//operator so the value(new value coming) as next input becomes an operator, 237 + ...
    else if (num1.isEmpty || operator.isEmpty)
// here we check if num1 and op are emoty, we want to if num1 is empty we keep
// adding any new number to num1 and when the operator is not empty, we can't add any
// further number to num1
    {
      //first we check if our number entered is dot, if it is it skips the first if
//statement and runs for if else
      // NEW: Removed duplicate condition for clarity
      if (value == Btn.dot && num1.contains(Btn.dot)) return;
// here say user entered a dot so we checked if our number has a dot, if it does we don't
// want to append another value, if that's the case we just return from it

      if (value == Btn.dot && (num1.isEmpty || num1 == Btn.dot))
      /*Here the second if we are checking if dot is clicked and the is no value in num1
 so we have .23 for example, we want to add a 0 in front of that 0 so user doesn't
 see .23, instead they see 0.23
 */
      {
        value = "0${Btn.dot}";
      }
      //we are done with num1, so we add the numbers to num1
      num1 += value;
      isCalculated = false; // NEW: Reset flag
    }
// we can copy thesame else if statement and repeat for num2
// copied code so don't be confused by the comments

    else //here checking if op is not empty insead
//else we just append values to num1
// here hen operator is not empty then we starting adding values to num2 hence appending to
//num 1
    {
      //now we check of dot case
      // NEW: Removed duplicate condition for clarity
      if (value == Btn.dot && num2.contains(Btn.dot)) return;
// here say user entered a dot so we checked if our number has a dot, if it does we don't
// want to append another value, if that's the case we just return from it

      if (value == Btn.dot && (num2.isEmpty || num2 == Btn.dot))
      /*Here the second if we are checking if dot is clicked and the is no value in num1
 so we have .23 for example, we want to add a 0 in front of that 0 so user doesn't
 see .23, instead they see 0.23
 */
      {
        value = "0${Btn.dot}";
      }
      //we are done with num1, so we add the numbers to num2
      num2 += value;
      isCalculated = false; // NEW: Reset flag
    }

    setState(() {});
  }
}
