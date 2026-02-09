module Generator4

import IO;
import Set;
import List;
import String;
import ParseTree;

import Syntax;
import Parser;

// Sección 7: generación DIRECTA desde CST (concrete syntax), sin AST/Implode.

public str generator4(Tree cst) {
  set[str] persons = {
    "<name>"
    | /(PersonTasks) `Person <ID name> <Task+ tasks>` := cst
  };

  list[str] ps = sort(toList(persons));

  str rVal = "";
  rVal += "Info of the planning DepartmentABC\n";
  rVal += "All Persons:\n";
  for (p <- ps) {
    rVal += "        " + p + "\n";
  }

  rVal += "All actions of tasks:\n";
  rVal += "======\n";
  rVal += printTaskWithDuration(cst) + "\n";
  rVal += "=====\n";
  rVal += "Other way of listing all tasks:\n";
  rVal += printTaskWithoutDuration(cst) + "\n";

  return rVal;
}

str printTaskWithDuration(Tree cst) {
  list[str] lines = [];

  for (<a, p, d> <-
      [ <action, prio, duration>
      | /(Task) `Task <Action action> priority: <INT prio> <Duration? duration>` := cst
      ]) {

    str dur = printDuration(d);
    lines += "        " + printAction(a) + " " + p + (dur == "" ? "" : " " + dur);
  }

  return intercalate(" &\n", lines);
}

str printTaskWithoutDuration(Tree cst) {
  list[str] lines = [];

  for (<a, p> <-
      [ <action, prio>
      | /(Task) `Task <Action action> priority: <INT prio> <Duration? duration>` := cst
      ]) {
    lines += "        " + printAction(a) + " " + p;
  }

  return intercalate(" ,\n", lines);
}

str printAction(Tree action) {
  if (/(LunchAction) `Lunch <ID location>` := action)
    return "Lunch at location " + "<location>";

  if (/(MeetingAction) `Meeting <STRING topic>` := action) {
    str t = stripQuotes("<topic>");
    return "Meeting with topic " + t;
  }

  if (/(PaperAction) `Report <ID report>` := action)
    return "Paper for journal " + "<report>";

  if (/(PaymentAction) `Pay <INT amount> euro` := action)
    return "Pay " + "<amount>" + " Euro";

  return "Unknown action!";
}

str printDuration(Tree durationOpt) {
  // Duration? en CST viene como: appl(regular(opt(sort("Duration"))), [...])

  // Caso vacío: []
  if (appl(regular(opt(sort("Duration"))), []) := durationOpt) {
    return "";
  }

  // Caso presente: [d]
  if (appl(regular(opt(sort("Duration"))), [Tree d]) := durationOpt) {
    if (/(Duration) `duration: <INT dl> <TimeUnit unit>` := d) {
      str u = "";
      if (/(Minute) `min`  := unit) u = "m";
      if (/(Hour)   `hour` := unit) u = "h";
      if (/(Day)    `day`  := unit) u = "d";
      if (/(Week)   `week` := unit) u = "w";
      return "with duration: <dl> <u>";
    }
  }

  return "";
}

str stripQuotes(str s) {
  if (size(s) >= 2 && s[0] == "\"" && s[size(s)-1] == "\"") {
    return s[1..size(s)-1];
  }
  return s;
}
