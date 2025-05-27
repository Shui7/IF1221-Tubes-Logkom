clamp(X, Min, Max, X) :-
  X >= Min,
  X =< Max.
clamp(X, Min, _, Min) :-
  X < Min.
clamp(X, _, Max, Max) :-
  X > Max.

/* List Utils (counting from head to tail with 0 based counter) */
% getAt([H|T], 0, Result):-
%   Result = H,
%   !.
% getAt([H|T], At, Result):-
%   At > 0,
%   At1 is At-1,
%   getAt(T, At, Result).
% getSubListRight(List, 0, Result):-
%   Result = List,
%   !.
% getSubListRight([H|T], Left, Result):-
%   Left > 0,
%   Left1 is Left-1,
%   getSubListRight(T, Left1, Result).
% getSubListLeft
% shiftLeft([H|T], Result):-
%   Result = T.
% insertFirst(List, Data, Result):-
%   Result = [Data|List].
% deleteAt(List, At, ResultData, ResultList):-
%   getAt(List, At, ResultData),
%   At1 is At+1,
%   getSubListRight(List, At1, SubList),
%   append()
