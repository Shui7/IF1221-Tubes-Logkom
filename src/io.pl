readIntValidation(Left, Right, Result):-
    format('Pilih (~d to ~d): ', [Left, Right]), read(Input),
    (
        (\+ integer(Input); Input < Left; Input > Right) -> write('Input salah'), nl, (readIntValidation(Left, Right, Result1), Result is Result1);
        Result is Input
    ).

readStringValidation(Result):-
    read(Input),
    ((Input = '') 
        ->  write('Input salah'), nl, (readStringValidation(Result1), Result = Result1)
        ;   Result = Input
    ).