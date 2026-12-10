grammar deliverable3;

// No embedded code, so this runs unchanged in the ANTLR Lab and in any target.
// A block ends when a line starts at column 0 again: NEWLINE is a line break
// followed by column 0, NEWLINE_INDENT is a line break followed by indentation.

program : NEWLINE* (statement (NEWLINE statement)* NEWLINE?)? EOF ;

statement : simple_statement
          | if_statement
          | while_statement
          | for_statement
          | comment
          ;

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

if_statement : 'if' condition ':' suite
               (NEWLINE 'elif' condition ':' suite)*
               (NEWLINE 'else' ':' suite)?
             ;

while_statement : 'while' condition ':' suite ;

// for x in array1:   for i in range(5):   for i in range(0, 5):   for i in [1, 2]:
for_statement : 'for' ID 'in' iterable ':' suite ;
iterable : ID
         | array
         | range_call
         ;
range_call : 'range' '(' expr (',' expr (',' expr)?)? ')' ;

suite : NEWLINE_INDENT simple_statement (NEWLINE_INDENT simple_statement)* ;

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

MULTILINE_COMMENT : '\'\'\'' .*? '\'\'\'' ;

SINGLELINE_COMMENT : '#' ~[\r\n]* ; // added kleene star 

// both swallow blank lines; they differ in how the last line starts
NEWLINE        : ( '\r'? '\n' [ \t]* )* '\r'? '\n' ;
NEWLINE_INDENT : ( '\r'? '\n' [ \t]* )* '\r'? '\n' [ \t]+ ;
WS             : [ \t]+ -> skip ;
