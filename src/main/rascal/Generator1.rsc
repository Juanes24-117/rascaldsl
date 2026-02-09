module Generator1

import IO;
import AST;
import List;

data GenTask = genTask(str action = "", int prio = 0, str duration = "");

list[str] allPersons = [];
list[GenTask] allPlans = [];

str intercalate(str sep, list[str] xs) {
  if (xs == []) return "";
  str r = xs[0];
  for (x <- xs[1..]) r += sep + x;
  return r;
}

public str generator1(Planning ast) {
  allPersons = [];
  allPlans = [];
  generate(ast);

  str personsBlock = intercalate("\n", allPersons);

  str actionsBlock = intercalate(" &\n",
    [ "<plan.action> <plan.prio> <plan.duration>" | plan <- allPlans ]
  );

  str actionsBlock2 = intercalate(" ,\n",
    [ "<plan.action> <plan.prio>" | plan <- allPlans ]
  );

  return
    "Info of the planning DepartmentABC\n"
    + "All Persons:\n"
    + personsBlock + "\n"
    + "All actions of tasks:\n"
    + "======\n"
    + actionsBlock + "\n"
    + "=====\n"
    + "Other way of listing all tasks:\n"
    + actionsBlock2 + "\n";
}

void generate(Planning planning) {
  for (personTask <- planning.personList) generate(personTask);
}

void generate(PersonTasks personTasks) {
  allPersons += "<personTasks.name>";
  for (task <- personTasks.tasks) generate(task);
}

void generate(Task task) {
  GenTask rVal = genTask(action = generateAction(task.action));
  rVal.prio = task.prio;                 // <-- ya es int, NO toInt
  for (dur <- task.duration) rVal.duration = generateDuration(dur);
  allPlans += rVal;
}

str generateAction(Action action) {
  if (action.lunchAction?)   return generateAction(action.lunchAction);
  if (action.meetingAction?) return generateAction(action.meetingAction);
  if (action.paperAction?)   return generateAction(action.paperAction);
  if (action.paymentAction?) return generateAction(action.paymentAction);
  return "Unknown action!";
}

str stripQuotes(str s) {
  if (size(s) >= 2 && s[0] == "\"" && s[size(s)-1] == "\"") return s[1..size(s)-1];
  return s;
}

str generateAction(LunchAction lunchAction) {
  return "Lunch at location <lunchAction.location>";
}

str generateAction(MeetingAction meetingAction) {
  return "Meeting about <stripQuotes(meetingAction.topic)>";
}

str generateAction(PaperAction paperAction) {
  return "Report <paperAction.report>";
}

str generateAction(PaymentAction paymentAction) {
  return "Pay <paymentAction.amount> Euro";
}

str generateDuration(Duration dur) {
  return "with duration: <dur.dl> <generateDuration(dur.unit)>";
}

str generateDuration(TimeUnit timeUnit) {
  if (timeUnit.minute?) return "m";
  if (timeUnit.hour?)   return "h";
  if (timeUnit.day?)    return "d";
  if (timeUnit.week?)   return "w";
  return "";
}
