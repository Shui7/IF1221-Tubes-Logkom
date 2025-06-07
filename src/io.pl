readIntValidation(Left, Right, Result):-
    format('Pilih (~d to ~d): ', [Left, Right]), read(Input),
    (
        (\+ integer(Input); Input < Left; Input > Right) -> write('Wrong Input'), nl, (readIntValidation(Left, Right, Result1), Result is Result1);
        Result is Input
    ).