read_file(File, Lines) :-
    read_file_to_string(File, String, [encoding(utf8)]),
    split_string(String, "\n", "\r", Lines0),
    exclude(==(""), Lines0, Lines).

part_2 :-
    read_file('0x05/input.txt', Lines),
    maplist(string_chars, Lines, Chars),
    member(Buttons, Chars),
    split_at(Buttons, ' ', Chunks),
    maplist(removeBrackets, Chunks, Texts),
    maplist(convert_text, Texts, TextSymbols),
    % writeln(TextSymbols),
    explore(TextSymbols, PossibleValues),
    findall(V,
        (   between(1, 10000, I),
            arg(I, PossibleValues, Slot),
            nonvar(Slot),
            V is I - 1
        ),
    Values),
    sum_list(Values, Sum),
    writeln(Sum).


explore(Symbols, Visited) :-
    functor(Visited, visited, 10000),
    nb_setarg(1, Visited, 1),
    search([0], Symbols, Visited).

search([], _Instructions, _Visited).
search([Value|Rest], Instructions, Visited) :-
    apply_instructions(Instructions, Value, Visited, Rest, NextStates),

    % maplist(apply(Value), Instructions, Results),
    % append(Results, Rest, NeedsVisiting),
    % sort(NeedsVisiting, NeedsVisitingUnique),
    % exclude(is_member(NextVisitedAcc), NeedsVisitingUnique, NVUNNVNotVisited),
    % exclude(is_more_than_4_digits, NVUNNVNotVisited, NVUNNVNVMaxFourChars),
    % length(Rest, Lr),
    % length(VisitedAcc, Lv),
    % write(Lr), write( - ), writeln(Lv),
    search(NextStates, Instructions, Visited).


apply_instructions([], _Value, _Visited, StatesToExplore, StatesToExplore).
apply_instructions([Ins|Rest], Value, Visited, StatesToExploreAcc, StatesToExplore) :-
    (   apply(Value, Ins, Result),
        Result =< 9999,
        Idx is Result + 1,
        arg(Idx, Visited, Slot), var(Slot)
    ->  nb_setarg(Idx, Visited, 1),
        NextStatesToExploreAcc = [Result|StatesToExploreAcc]
    ;   NextStatesToExploreAcc = StatesToExploreAcc
    ),
    apply_instructions(Rest, Value, Visited, NextStatesToExploreAcc, StatesToExplore).


is_member(List, Value) :-
    memberchk(Value, List).
is_more_than_4_digits(N) :-
    N > 9999.





removeBrackets(List, Removed) :-
    append([['['], Removed, [']']], List).


split_at(List, Char, Chunks) :- split_at(List, Char, [], Chunks).
split_at([], _Char, CurrentAcc, [Chunk]) :-
    reverse(CurrentAcc, Chunk).
split_at([C|Rest], Char, CurrentAcc, [Chunk|RestChunks]) :-
    C == Char, !,
    reverse(CurrentAcc, Chunk),
    split_at(Rest, Char, [], RestChunks).
split_at([C|Rest], Char, CurrentAcc, Chunks) :-
    Char \== C,
    split_at(Rest, Char, [C|CurrentAcc], Chunks).



replace_all([], _What, _To, []).
replace_all([H|T], What, To, [H|Res]) :-
    H \== What,
    replace_all(T, What, To, Res), !.
replace_all([What|T], What, To, [To|Res]) :-
    replace_all(T, What, To, Res), !.

convert_text([*,Number], mult(N)) :- atom_number(Number, N).
convert_text([/,Number], div(N)) :- atom_number(Number, N).
convert_text([A,-,>,B], replace(A, B)).
convert_text([o,c,t], oct).
convert_text([b,k,s,p], bksp).
convert_text([Number], num(N)) :- atom_number(Number, N).

apply(CurrentState, mult(N), NextState) :- NextState is CurrentState * N.
apply(CurrentState,  div(N), NextState) :- NextState is CurrentState // N.
apply(CurrentState,    bksp, NextState) :- NextState is CurrentState // 10.
apply(CurrentState,  num(N), NextState) :- NextState is CurrentState * 10 + N.

apply(CurrentState, replace(A, B), NextState) :-
    string_chars(CurrentState, Chars),
    replace_all(Chars, A, B, Replaced),
    number_to_chars(NextState, Replaced).

% Blatantly gemini :p
apply(CurrentState, oct, NextState) :-
    format(atom(Res), '~8r', [CurrentState]),
    atom_number(Res, NextState).
