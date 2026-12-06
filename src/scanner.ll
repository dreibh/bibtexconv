/*
 * ==========================================================================
 *                ____  _ _   _____   __  ______
 *                | __ )(_) |_|_   _|__\ \/ / ___|___  _ ____   __
 *                |  _ \| | '_ \| |/ _ \  / |   / _ \| '_ \ \ / /
 *                | |_) | | |_) | |  __//  \ |__| (_) | | | \ V /
 *                |____/|_|_.__/|_|\___/_/\_\____\___/|_| |_|\_/
 *
 *                          ---  BibTeX Converter  ---
 *                   https://www.nntb.no/~dreibh/bibtexconv/
 * ==========================================================================
 *
 * BibTeX Converter
 * Copyright (C) 2010-2026 by Thomas Dreibholz
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 * Contact: thomas.dreibholz@gmail.com
 */

%{
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <string>

#include "grammar.hh"

void yyerror(const char* errorText);

static std::string tokenString;
static std::string commentString;
static int         braceLevel = 0;
%}

%option 8bit
%option yylineno
%option nounput
%option nodefault

%x ENTRY_TYPE
%x QUOTED_STRING
%x BRACED_STRING
%x COMMENT

LATIN    [a-zA-Z]
EURO     (\xc3[\x80-\xbf]|[\xc4\xc5][\x80-\xbf])
CYRILLIC (\xd0[\x80-\xbf]|\xd1[\x80-\xbf])
GREEK    (\xce[\x80-\xbf]|\xcf[\x80-\xbf])
CJK      ([\xe3-\xe9][\x80-\xbf][\x80-\xbf])


%%

 /* ====== Basic tokens ================================================================== */
"@"                     { BEGIN ENTRY_TYPE; return T_AT; }
"{"                     { return T_OpeningBrace;         }
"}"                     { return T_ClosingBrace;         }
","                     { return T_Comma;                }


 /* ====== Entry type (immediately following '@') ======================================== */
<ENTRY_TYPE>[ \t\r\n]+                                                   { }
<ENTRY_TYPE>[aA][rR][tT][iI][cC][lL][eE]                                 { BEGIN INITIAL; return T_Article;         }
<ENTRY_TYPE>[bB][oO][oO][kK]                                             { BEGIN INITIAL; return T_Book;            }
<ENTRY_TYPE>[bB][oO][oO][kK][lL][eE][tT]                                 { BEGIN INITIAL; return T_Booklet;         }
<ENTRY_TYPE>[dD][aA][tT][aA][sS][eE][tT]                                 { BEGIN INITIAL; return T_Dataset;         }
<ENTRY_TYPE>[dD][aA][tT][aA]                                             { BEGIN INITIAL; return T_Data;            }
<ENTRY_TYPE>[cC][oO][nN][fF][eE][rR][eE][nN][cC][eE]                     { BEGIN INITIAL; return T_InProceedings;   }
<ENTRY_TYPE>[iI][nN][bB][oO][oO][kK]                                     { BEGIN INITIAL; return T_InBook;          }
<ENTRY_TYPE>[iI][nN][cC][oO][lL][lL][eE][cC][tT][iI][oO][nN]             { BEGIN INITIAL; return T_InCollection;    }
<ENTRY_TYPE>[iI][nN][pP][rR][oO][cC][eE][eE][dD][iI][nN][gG][sS]         { BEGIN INITIAL; return T_InProceedings;   }
<ENTRY_TYPE>[mM][aA][nN][uU][aA][lL]                                     { BEGIN INITIAL; return T_Manual;          }
<ENTRY_TYPE>[mM][aA][sS][tT][eE][rR][sS][tT][hH][eE][sS][iI][sS]         { BEGIN INITIAL; return T_MastersThesis;   }
<ENTRY_TYPE>[mM][iI][sS][cC]                                             { BEGIN INITIAL; return T_Misc;            }
<ENTRY_TYPE>[oO][nN][lL][iI][nN][eE]                                     { BEGIN INITIAL; return T_Online;          }
<ENTRY_TYPE>[tT][eE][cC][hH][rR][eE][pP][oO][rR][tT]                     { BEGIN INITIAL; return T_TechReport;      }
<ENTRY_TYPE>[pP][hH][dD][tT][hH][eE][sS][iI][sS]                         { BEGIN INITIAL; return T_PhDThesis;       }
<ENTRY_TYPE>[pP][rR][oO][cC][eE][eE][dD][iI][nN][gG][sS]                 { BEGIN INITIAL; return T_Proceedings;     }
<ENTRY_TYPE>[uU][nN][pP][uU][bB][lL][iI][sS][hH][eE][dD]                 { BEGIN INITIAL; return T_Unpublished;     }
<ENTRY_TYPE>[sS][oO][fF][tT][wW][aA][rR][eE][mM][oO][dD][uU][lL][eE]     { BEGIN INITIAL; return T_SoftwareModule;  }
<ENTRY_TYPE>[sS][oO][fF][tT][wW][aA][rR][eE][vV][eE][rR][sS][iI][oO][nN] { BEGIN INITIAL; return T_SoftwareVersion; }
<ENTRY_TYPE>[sS][oO][fF][tT][wW][aA][rR][eE]                             { BEGIN INITIAL; return T_Software;        }
<ENTRY_TYPE>[cC][oO][dD][eE][fF][rR][aA][gG][mM][eE][nN][tT]             { BEGIN INITIAL; return T_CodeFragment;    }
<ENTRY_TYPE>({LATIN}|{EURO}|{CYRILLIC}|{GREEK}|{CJK}|[0-9\-\.\+\:\_/])+  { BEGIN INITIAL; return (unsigned char)*yytext; }
<ENTRY_TYPE>.                                                            { BEGIN INITIAL; return (unsigned char)*yytext; }
<ENTRY_TYPE><<EOF>>                                                      { BEGIN INITIAL; yyterminate();            }


 /* ====== Assignment of quoted string =================================================== */
=[ \t\r\n]*\"           {
                           BEGIN QUOTED_STRING;
                           tokenString = "";
                           braceLevel  = 0;
                        }
<QUOTED_STRING>\\\\     { tokenString += "\\\\"; }
<QUOTED_STRING>\\\"     { tokenString += "\\\""; }
<QUOTED_STRING>\\\{     { tokenString += "\\{";  }
<QUOTED_STRING>\\\}     { tokenString += "\\}";  }
<QUOTED_STRING>\{       { tokenString += '{'; braceLevel++; }
<QUOTED_STRING>\}       {
                           tokenString += '}';
                           if(braceLevel > 0) {
                              braceLevel--;
                           }
                        }
<QUOTED_STRING>\"       {
                           if(braceLevel > 0) {
                              tokenString += '"';
                           }
                           else {
                              BEGIN INITIAL;
                              yylval.iText = strdup(tokenString.c_str());
                              return T_String;
                           }
                        }
<QUOTED_STRING>\r\n     { tokenString += '\n';    }
<QUOTED_STRING>\n       { tokenString += '\n';    }
<QUOTED_STRING>.        { tokenString += *yytext; }
<QUOTED_STRING><<EOF>>  {
                           BEGIN INITIAL;
                           yyerror("unterminated quoted string");
                           yyterminate();
                        }


 /* ====== Assignment of braced string =================================================== */
=[ \t\r\n]*\{           {
                           BEGIN BRACED_STRING;
                           tokenString = "";
                           braceLevel  = 1;
                        }
<BRACED_STRING>\\\\     { tokenString += "\\\\"; }
<BRACED_STRING>\\\{     { tokenString += "\\{";  }
<BRACED_STRING>\\\}     { tokenString += "\\}";  }
<BRACED_STRING>\{       { tokenString += '{'; braceLevel++; }
<BRACED_STRING>\}       {
                           braceLevel--;
                           if(braceLevel > 0) {
                              tokenString += '}';
                           }
                           else {
                              BEGIN INITIAL;
                              yylval.iText = strdup(tokenString.c_str());
                              return T_String;
                           }
                        }
<BRACED_STRING>\r\n     { tokenString += '\n';    }
<BRACED_STRING>\n       { tokenString += '\n';    }
<BRACED_STRING>.        { tokenString += *yytext; }
<BRACED_STRING><<EOF>>  {
                           BEGIN INITIAL;
                           yyerror("unterminated braced string");
                           yyterminate();
                        }


 /* ====== Assignment of keyword ========================================================= */
=[ \t\r\n]*({LATIN}|[0-9\-\.\+\:\_])+ {
                           const char* p = strchr(yytext, '=') + 1;
                           while(isspace((unsigned char)*p)) { p++; }
                           yylval.iText = strdup(p);
                           return T_String;
                        }


 /* ====== Comment ======================================================================= */
"%"|"\\%"               { BEGIN COMMENT; commentString = ""; }
<COMMENT>\r?\n          {
                           BEGIN INITIAL;
                           yylval.iText = strdup(commentString.c_str());
                           return T_Comment;
                        }
<COMMENT>.              { commentString += *yytext; }
<COMMENT><<EOF>>        {
                           BEGIN INITIAL;
                           yylval.iText = strdup(commentString.c_str());
                           return T_Comment;
                        }


 /* ====== Keywords (citation keys and field names) ====================================== */
({LATIN}|{EURO}|{CYRILLIC}|{GREEK}|{CJK}|[0-9\-\.\+\:\_/])+ {
                           yylval.iText = strdup(yytext);
                           return T_Keyword;
                        }


 /* ====== Miscellaneous ================================================================= */
[ \t\r\n]+              { }
.                       { return (unsigned char)*yytext; }

%%


// ###### Line wrap #########################################################
int yywrap()
{
   return 1;
}


// ###### Print error #######################################################
void yyerror(const char* errorText)
{
   fprintf(stderr, "ERROR in line %d: %s\n", yylineno, errorText);
}
