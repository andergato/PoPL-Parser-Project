grammar deliverable3;

// each indentation level has its own newline token:
// NEWLINE = column 0,
// NEWLINE_INDENT = one level (a tab or 4 spaces), NEWLINE_INDENT2 = two levels, so forth.
// The lexer finds the longest match, so a line starting with two levels becomes NEWLINE_INDENT2.

program : NEWLINE* (statement (NEWLINE statement)* NEWLINE?)? EOF ;

// level 0 (top level)
statement : simple_statement
          | comment
          | while_statement
          | for_statement
          | if_statement
          ;
while_statement : while_head suite1 ;
for_statement   : for_head suite1 ;
if_statement    : if_head suite1 (NEWLINE elif_head suite1)* (NEWLINE else_head suite1)? ;

// level 1 
suite1 : NEWLINE_INDENT stmt1 (NEWLINE_INDENT stmt1)* ;
stmt1  : simple_statement
       | comment
       | while_stmt1
       | for_stmt1
       | if_stmt1
       ;
while_stmt1 : while_head suite2 ;
for_stmt1   : for_head suite2 ;
if_stmt1    : if_head suite2 (NEWLINE_INDENT elif_head suite2)* (NEWLINE_INDENT else_head suite2)? ;

// level 2
suite2 : NEWLINE_INDENT2 stmt2 (NEWLINE_INDENT2 stmt2)* ;
stmt2  : simple_statement
       | comment
       | while_stmt2
       | for_stmt2
       | if_stmt2
       ;
while_stmt2 : while_head suite3 ;
for_stmt2   : for_head suite3 ;
if_stmt2    : if_head suite3 (NEWLINE_INDENT2 elif_head suite3)* (NEWLINE_INDENT2 else_head suite3)? ;

// level 3 
suite3 : NEWLINE_INDENT3 stmt3 (NEWLINE_INDENT3 stmt3)* ;
stmt3  : simple_statement
       | comment
       ;

// shared block for logic
while_head : 'while' condition ':' ;
for_head   : 'for' ID 'in' iterable ':' ;
if_head    : 'if' condition ':' ;
elif_head  : 'elif' condition ':' ;
else_head  : 'else' ':' ;

iterable : ID
         | array
         | range_call
         ;
range_call : 'range' '(' expr (',' expr (',' expr)?)? ')' ;

simple_statement : assignment
                 | expr
                 ;

assignment : ID ASSIGN_OP expr
           | ID ASSIGN_OP array
           ;

expr : expr ('*' | '/' | '%') expr // pemdas
     | expr ('+' | '-') expr
     | '-' expr
     | '(' expr ')'
     | atom
     ;

// ID = var name | NUMBER = int or float | STRING = quoted literal text
atom : ID | NUMBER | STRING | BOOL ;

array : '[' (array_item (',' array_item)*)? ']' ;
array_item : expr | array ;

condition : 'not' condition
          | expr COMPARE_OP expr
          | '(' condition ')'
          | condition 'and' condition
          | condition 'or' condition
          | expr
          ;

comment : MULTILINE_COMMENT | SINGLELINE_COMMENT ;

COMPARE_OP : '<' | '>' | '<=' | '>=' | '==' | '!=' ;

// arithmetic operators (+ - * / %) are literals in expr above
ASSIGN_OP : '=' | '+=' | '-=' | '*=' | '/=' ;
BOOL   : 'True' | 'False' ;               // must stay above ID so they aren't var names
ID     : [a-zA-Z_][a-zA-Z0-9_]* ;
NUMBER : [0-9]+ ('.' [0-9]+)? ;           // negatives handled by '-' expr
STRING : '"' ~["\r\n]* '"'
       | '\'' ~['\r\n]* '\''              // 'a' and "a" are both valid strings
       ;

MULTILINE_COMMENT  : '\'\'\'' .*? '\'\'\'' ;
SINGLELINE_COMMENT : '#' ~[\r\n]* ;

// all swallow blank lines, differing on how many indents are at the start
// one level is either a tab or 4 spaces
NEWLINE         : BLANK_LINES ;
NEWLINE_INDENT  : BLANK_LINES LEVEL ;
NEWLINE_INDENT2 : BLANK_LINES LEVEL LEVEL ;
NEWLINE_INDENT3 : BLANK_LINES LEVEL LEVEL LEVEL ;
WS  : [ \t]+ -> skip ;

fragment BLANK_LINES : ( '\r'? '\n' [ \t]* )* '\r'? '\n' ;
fragment LEVEL       : '\t' | '    ' ;
