readIntValidation(Left, Right, Result):-
    write('>>> '), read(Input),
    (
        (\+ integer(Input); Input < Left; Input > Right) -> write('Wrong Input'), nl, (readIntValidation(Left, Right, Result1), Result is Result1);
        Result is Input
    ).