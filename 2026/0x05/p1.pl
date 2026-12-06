read_file(File, Lines) :-
    read_file_to_string(File, String, [encoding(utf8)]),
    split_string(String, "\n", "\r", Lines0),
    exclude(==(""), Lines0, Lines).

part_1 :-
    read_file('0x05/input.txt', Lines),
    maplist(string_chars, Lines, Chars),
    member(Buttons, Chars),
    % writeln(Buttons),
    split_at(Buttons, ' ', Chunks),
    maplist(removeBrackets, Chunks, Texts),
    writeln(Texts),
    writeln(""),
    findall(Combination, (
        member(A, Texts),
        member(B, Texts),
        member(C, Texts),
        (   Combination = [A, B, C]
        ;   Combination = [A, B]
        ;   Combination = [A]
        )
    ), Combinations),
    maplist(reduce_each, Combinations, Results),
    % reduce(apply, Texts, 0, FinalState),
    removeDuplicates(Results, [], UniqResults),
    sum_list(UniqResults, Sum),
    writeln(Sum).

removeBrackets(List, Removed) :-
    append([['['], Removed, [']']], List).

removeDuplicates([], Acc, Acc).
removeDuplicates([H|T], Acc, Uniq) :-
    (   memberchk(H, Acc) -> removeDuplicates(T, Acc, Uniq)
    ;   removeDuplicates(T, [H|Acc], Uniq)
    ).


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

reduce_each(List, Result) :-
    reduce(apply, List, 0, Result).
reduce(_, [], State, State).
reduce(Pred, [H|T], State, FinalState) :-
    call(Pred, H, State, NextState),
    reduce(Pred, T, NextState, FinalState).


replace_all([], _What, _To, []).
replace_all([H|T], What, To, [H|Res]) :-
    H \== What,
    replace_all(T, What, To, Res), !.
replace_all([What|T], What, To, [To|Res]) :-
    replace_all(T, What, To, Res), !.


apply([*,Number], CurrentState, NextState) :-
    atom_number(Number, N),
    NextState is CurrentState * N.

apply([/,Number], CurrentState, NextState) :- 
    atom_number(Number, N),
    Div is CurrentState / N,
    floor(Div, NextState).

apply([As,-,>,Bs], CurrentState, NextState) :-
    string_chars(CurrentState, Chars),
    replace_all(Chars, As, Bs, Replaced),
    number_to_chars(NextState, Replaced).

% Blatantly gemini :p
apply([o,c,t], CurrentState, NextState) :-
    format(atom(Res), '~8r', [CurrentState]),
    atom_number(Res, NextState).

apply([b,k,s,p], CurrentState, NextState) :-
    Div is CurrentState / 10,
    floor(Div, NextState).


apply([Number], CurrentState, NextState) :-
    atom_number(Number, N),
    NextState is CurrentState * 10 + N.