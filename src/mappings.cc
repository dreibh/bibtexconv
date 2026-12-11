// ==========================================================================
//                ____  _ _   _____   __  ______
//                | __ )(_) |_|_   _|__\ \/ / ___|___  _ ____   __
//                |  _ \| | '_ \| |/ _ \  / |   / _ \| '_ \ \ / /
//                | |_) | | |_) | |  __//  \ |__| (_) | | | \ V /
//                |____/|_|_.__/|_|\___/_/\_\____\___/|_| |_|\_/
//
//                          ---  BibTeX Converter  ---
//                   https://www.nntb.no/~dreibh/bibtexconv/
// ==========================================================================
//
// BibTeX Converter
// Copyright (C) 2010-2027 by Thomas Dreibholz
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program.  If not, see <http://www.gnu.org/licenses/>.
//
// Contact: thomas.dreibholz@gmail.com

#include "mappings.h"

#include <algorithm>
#include <assert.h>
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>


// ###### Constructor #######################################################
Mappings::Mappings()
{
}


// ###### Destructor ########################################################
Mappings::~Mappings()
{
   std::map<const std::string, MappingEntry*>::iterator iterator = MappingSet.begin();
   while(iterator != MappingSet.end()) {
      delete iterator->second;
      iterator = MappingSet.erase(iterator);
   }
}


// ###### Split line into columns ###########################################
int Mappings::splitLine(const char**       columnArray,
                        const unsigned int maxColumns,
                        char*              line,
                        const unsigned int lineLength)
{
   assert(maxColumns >= 1);
   for(unsigned int i = 0; i < maxColumns; i++) {
      columnArray[i] = nullptr;
   }

   bool         escaped      = false;
   bool         quoted       = false;
   bool         columnQuoted = false;
   unsigned int column       = 0;
   for(unsigned int i = 0; i < lineLength; i++) {
      if(line[i] == 0x00) {
         break;
      }
      if(!escaped) {
         // ------ End of line ----------------------------------------------
         if( (line[i] == '\n') || (line[i] == '\r') ) {
            line[i] = 0x00;
            break;
         }

         // ------ Escape character -----------------------------------------
         if(line[i] == '\\') {
            if(columnArray[column] == nullptr) {
               columnArray[column] = &line[i];
            }
            escaped = true;
            continue;
         }

         // ------ Begin of column ------------------------------------------
         if(columnArray[column] == nullptr) {
            if(!isDelimiter(line[i])) {
               if(line[i] == '"') {   // Opening quote: unquote
                  quoted              = true;
                  columnQuoted        = true;
                  line[i]             = 0x00;
                  columnArray[column] = (i + 1 < lineLength) ? &line[i + 1] : &line[i];
               }
               else {
                  columnQuoted        = false;
                  columnArray[column] = &line[i];
               }
            }
         }

         // ------ Quote inside or closing column ---------------------------
         else if(line[i] == '"') {
            if(columnQuoted && quoted) {   // Closing quote: unquote
               quoted  = false;
               line[i] = 0x00;
            }
            else {
               quoted = !quoted;
            }
         }

         // ------ End of column --------------------------------------------
         else if(!quoted && isDelimiter(line[i])) {
            line[i] = 0x00;
            while( (i + 1 < lineLength) && isDelimiter(line[i + 1]) ) {
               i++;
            }
            columnQuoted = false;
            column++;
            if(column >= maxColumns) {
               break;
            }
         }
      }
      else {
         escaped = false;
      }
   }
   if( (column < maxColumns) && (columnArray[column] != nullptr) ) {
      column++;
   }
   return column;
}


// ###### Add mapping #######################################################
bool Mappings::addMapping(const std::string& mappingName,
                          const std::string& mappingFileName,
                          const std::string& keyColumn,
                          const std::string& valueColumn)
{
   FILE* mappingFile = fopen(mappingFileName.c_str(), "r");
   if(mappingFile == nullptr) {
      fprintf(stderr, "ERROR: Unable to open mapping file %s: %s!\n",
              mappingFileName.c_str(), strerror(errno));
      return false;
   }

   char*              line       = nullptr;
   size_t             bufferSize = 0;
   const unsigned int maxColumns = 64;
   const char*        columnArray[maxColumns];

   ssize_t lineLength = getline(&line, &bufferSize, mappingFile);
   if( (lineLength < 0) && (!feof(mappingFile)) ) {
      fprintf(stderr, "ERROR: Unable to read from mapping file %s: %s\n",
              mappingFileName.c_str(), strerror(errno));
      free(line);
      fclose(mappingFile);
      return false;
   }

   // ====== Get column names on first line =================================
   const unsigned int columnsInFile =
      (lineLength >= 0) ?
         (unsigned int)splitLine(columnArray, maxColumns,
                                 line, (unsigned int)lineLength) : 0;

   // ====== Identify key and value column ==================================
   int keyColumnIndex   = -1;
   int valueColumnIndex = -1;
   for(unsigned int i = 0; i < columnsInFile; i++) {
      if( (keyColumnIndex == -1) && (strcmp(columnArray[i], keyColumn.c_str()) == 0) ) {
         keyColumnIndex = (int)i;
      }
      if( (valueColumnIndex == -1) && (strcmp(columnArray[i], valueColumn.c_str()) == 0) ) {
         valueColumnIndex = (int)i;
      }
   }
   if(keyColumnIndex < 0) {
      fprintf(stderr, "ERROR: Key column %s not found in mapping file %s!\n",
              keyColumn.c_str(), mappingFileName.c_str());
      free(line);
      fclose(mappingFile);
      return false;
   }
   if(valueColumnIndex < 0) {
      fprintf(stderr, "ERROR: Value column %s not found in mapping file %s!\n",
              valueColumn.c_str(), mappingFileName.c_str());
      free(line);
      fclose(mappingFile);
      return false;
   }

   // ====== Add or reuse mapping ===========================================
   MappingEntry* mappingEntry = nullptr;
   std::map<const std::string, MappingEntry*>::iterator existingMapping =
      MappingSet.find(mappingName);
   if(existingMapping != MappingSet.end()) {
      mappingEntry = existingMapping->second;
   }
   else {
      mappingEntry = new MappingEntry;
      assert(mappingEntry != nullptr);
      mappingEntry->Name = mappingName;
      MappingSet.insert(std::pair<std::string, MappingEntry*>(
         mappingEntry->Name, mappingEntry));
   }

   // ====== Read data ======================================================
   const unsigned int columnsToProcess =
      1U + (unsigned int)std::max(keyColumnIndex, valueColumnIndex);
   assert(columnsToProcess <= maxColumns);
   while( (lineLength = getline(&line, &bufferSize, mappingFile)) > 0 ) {
      size_t firstNonSpace = 0;
      while( ((ssize_t)firstNonSpace < lineLength) && isDelimiter(line[firstNonSpace]) ) {
         firstNonSpace++;
      }
      if( ((ssize_t)firstNonSpace < lineLength) && (line[firstNonSpace] != '#') ) {
         const unsigned int columns =
            (unsigned int)splitLine(columnArray, maxColumns,
                                    line, (unsigned int)lineLength);
         if( (columns >= columnsToProcess) &&
             (columnArray[keyColumnIndex] != nullptr) &&
             (columnArray[valueColumnIndex] != nullptr) ) {
            const std::string key(columnArray[keyColumnIndex]);
            const std::string value(columnArray[valueColumnIndex]);
            std::map<const std::string, const std::string>::iterator existingKey =
               mappingEntry->Mappings.find(key);
            if(existingKey != mappingEntry->Mappings.end()) {
               mappingEntry->Mappings.erase(existingKey);
            }
            mappingEntry->Mappings.insert(
               std::pair<std::string, std::string>(key, value));
         }
      }
   }

   // ====== Handle read errors =============================================
   if( (lineLength < 0) && (!feof(mappingFile)) ) {
      fprintf(stderr, "ERROR: Unable to read from mapping file %s: %s\n",
              mappingFileName.c_str(), strerror(errno));
      free(line);
      fclose(mappingFile);
      return false;
   }

   free(line);
   fclose(mappingFile);
   return true;
}


// ###### Apply mapping #####################################################
const MappingEntry* Mappings::findMapping(const std::string& mappingName) const
{
   std::map<const std::string, MappingEntry*>::const_iterator found = MappingSet.find(mappingName);
   if(found != MappingSet.end()) {
      return found->second;
   }
   return nullptr;
}


// ###### Apply mapping #####################################################
bool Mappings::map(const MappingEntry* mappingEntry,
                   const std::string&  key,
                   std::string&        value) const
{
   assert(mappingEntry != nullptr);
   std::map<const std::string, const std::string>::const_iterator found =
      mappingEntry->Mappings.find(key);
   if(found != mappingEntry->Mappings.end()) {
      value = found->second;
      return true;
   }
   return false;
}
