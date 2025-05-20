clamp(X, Min, Max, X) :-
  X >= Min,
  X =< Max.
clamp(X, Min, _, Min) :-
  X < Min.
clamp(X, _, Max, Max) :-
  X > Max.