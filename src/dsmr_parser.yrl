Nonterminals telegram data object attributes attribute value.

Terminals header checksum float int obis string timestamp eol '*' '(' ')'.

Rootsymbol telegram.

telegram -> header eol eol data checksum eol : {value('$1'), value('$5'), '$4'}.

data -> object eol data : ['$1' | '$3'].
data -> '$empty' : [].

object -> obis attributes : {value('$1'), '$2'}.

attributes -> attribute attributes : ['$1' | '$2'].
attributes -> attribute : ['$1'].

attribute -> '(' value ')' : '$2'.
attribute -> '(' ')' : nil.

value -> float '*' string : {measurement, {tagged('$1'), value('$3')}}.
value -> int '*' string : {measurement, {tagged('$1'), value('$3')}}.

value -> float : {string, value('$1')}.
value -> int : {string, value('$1')}.
value -> obis : tagged('$1').
value -> string : tagged('$1').
value -> timestamp : tagged('$1').

Erlang code.

value({_, _, V}) ->
  V.

tagged({T, _, V}) ->
  {T, V}.
