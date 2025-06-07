clamp(X, Min, Max, X) :-
  X >= Min,
  X =< Max.
clamp(X, Min, _, Min) :-
  X < Min.
clamp(X, _, Max, Max) :-
  X > Max.

printRepeat(0, _) :- !.
printRepeat(N, Str) :-
  N > 0,
  write(Str),
  N1 is N - 1,
  printRepeat(N1, Str).

writeListMember(List, Idx, MinChar) :-
  length(List, Length),
  ( (Idx >= Length; Idx < 0) 
    ->  CharCount is 0
    ;   nth0(Idx, List, Line), write(Line), atom_length(Line, CharCount)
  ),
  ( CharCount < MinChar
    ->  printRepeat(MinChar - CharCount, ' ')
    ;   true
  ).

randomMember(List, Member) :-
  length(List, Length),  
  random(0, Length, Index),
  nth0(Index, List, Member).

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
