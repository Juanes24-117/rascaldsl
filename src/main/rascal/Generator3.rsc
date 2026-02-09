module Generator3

import IO;
import Set;
import List;
import AST;
import Syntax;
import String;

import Parser;
import Implode;

public str generator3(cast) {
  ast = implode(cast);

  // { ... } devuelve set[str], pero intercalate necesita list[str]
  list[str] persons = sort(toList({ name | /personTasks(name, _) := ast }));
  str personsBlock = intercalate("\n", [ "        <n>" | n <- persons ]);

  str rVal =
    "Info of the planning DepartmentABC\n"
    + "All Persons:\n"
    + personsBlock + "\n"
    + "All actions of tasks:\n"
    + "======\n"
    + "        <printTaskWithDuration(ast)>\n"
    + "=====\n"
    + "Other way of listing all tasks:\n"
    + "        <printTaskWithoutDuration(ast)>\n";

  return rVal;
}

str printTaskWithDuration(ast) {
  list[str] lines = [];

  for (<a, p, d> <- [ <action, prio, duration> | /task(action, prio, duration) := ast ]) {
    lines += "<printAction(a)> <p> <printDuration(d)>";
  }

  return intercalate(" &\n        ", lines);
}

str printTaskWithoutDuration(ast) {
  list[str] lines = [];

  for (<a, p> <- { <action, prio> | /task(action, prio, _) := ast }) {
    lines += "<printAction(a)> <p>";
  }

  return intercalate(" ,\n        ", lines);
}

str printAction(action) {
  if (/lunchAction(location) := action)  return "Lunch at location <location>";

  if (/meetingAction(topic) := action) {
    str t = replaceAll(topic, "\"", "");
    return "Meeting with topic <t>";
  }

  if (/paperAction(report) := action)   return "Paper for journal <report>";
  if (/paymentAction(amount) := action) return "Pay <amount> Euro";

  return "Unknown action!";
}

str printDuration(duration) {
  // duration es opcional (lista vacía o con 1 Duration)
  if (/duration(dl, unit) := duration) {
    str u = "";
    if (/minute() := unit) u = "m";
    if (/hour()   := unit) u = "h";
    if (/day()    := unit) u = "d";
    if (/week()   := unit) u = "w";
    return "with duration: <dl> <u>";
  }
  return "";
}
