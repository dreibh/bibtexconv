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

#include <assert.h>
#include <ctype.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include <algorithm>
#include <string>
#include <vector>

#include "publicationset.h"


// ###### Escape XML attribute value without altering '~' or '--' ###########
static std::string xmlEscapeTarget(const std::string& str)
{
   std::string result;
   result.reserve(str.size());
   for(const char c : str) {
      switch(c) {
         case '&':  result += '&'; result += "amp;";  break;
         case '<':  result += '&'; result += "lt;";   break;
         case '>':  result += '&'; result += "gt;";   break;
         case '"':  result += '&'; result += "quot;"; break;
         case '\'': result += '&'; result += "apos;"; break;
         default:   result += c;                      break;
      }
   }
   return result;
}


// ###### Compare publication subdivision hierarchy #########################
static bool sameSubdivisionField(const Node* pub1,
                                 const Node* pub2,
                                 const char* field)
{
   const Node* c1 = findChildNode(const_cast<Node*>(pub1), field);
   const Node* c2 = findChildNode(const_cast<Node*>(pub2), field);
   if( (c1 == nullptr) && (c2 == nullptr) ) {
      return true;
   }
   if( (c1 == nullptr) || (c2 == nullptr) ) {
      return false;
   }
   return (c1->value == c2->value);
}

static bool sameSubdivision(const Node*        pub1,
                            const Node*        pub2,
                            const std::string& type)
{
   if( (pub1 == nullptr) || (pub2 == nullptr) ) {
      return false;
   }
   if(!sameSubdivisionField(pub1, pub2, "year")) {
      return false;
   }
   if( (type == "month") || (type == "day") ) {
      if(!sameSubdivisionField(pub1, pub2, "month")) {
         return false;
      }
   }
   if(type == "day") {
      if(!sameSubdivisionField(pub1, pub2, "day")) {
         return false;
      }
   }
   return true;
}


// ###### Constructor #######################################################
PublicationSet::PublicationSet(const size_t maxSize)
{
   maxEntries = maxSize;
   publicationArray = new Node*[maxEntries];
   assert(publicationArray != nullptr);
   clearAll();
}


// ###### Destructor ########################################################
PublicationSet::~PublicationSet()
{
   delete [] publicationArray;
   maxEntries = 0;
   entries    = 0;
}


// ###### Clear complete set ################################################
void PublicationSet::clearAll()
{
   entries = 0;
   for(size_t i = 0; i < maxEntries; i++) {
      publicationArray[i] = nullptr;
   }
}


// ###### Add a single node #################################################
bool PublicationSet::add(Node* publication)
{
   assert(entries + 1 <= maxEntries);
   for(size_t i = 0; i < entries; i++) {
      if(publicationArray[i] == publication) {
         return false;
      }
   }
   publicationArray[entries] = publication;
   entries++;
   return true;
}


// ###### Add all nodes from collection #####################################
void PublicationSet::addAll(Node* publication)
{
   while(publication != nullptr) {
      if(add(publication)) {
         publication->anchor = publication->keyword;
      }
      publication = publication->next;
   }
}


// ###### Sort publications #################################################
void PublicationSet::sort(const std::string* sortKey,
                          const bool*        sortAscending,
                          const size_t       maxSortLevels)
{
   std::stable_sort(publicationArray, publicationArray + entries,
      [sortKey, sortAscending, maxSortLevels](const Node* node1, const Node* node2) -> bool {
         for(size_t i = 0; i < maxSortLevels; i++) {
            const Node* child1 = findChildNode(const_cast<Node*>(node1), sortKey[i].c_str());
            const Node* child2 = findChildNode(const_cast<Node*>(node2), sortKey[i].c_str());
            int result = 0;
            if( (child1 == nullptr) && (child2 != nullptr) ) {
               result = 1;
            }
            else if( (child1 != nullptr) && (child2 == nullptr) ) {
               result = -1;
            }
            else if( (child1 != nullptr) && (child2 != nullptr) ) {
               if(child1->value < child2->value) {
                  result = -1;
               }
               else if(child1->value > child2->value) {
                  result = 1;
               }
            }

            if(!sortAscending[i]) {
               result *= -1;
            }

            if(result != 0) {
               return (result < 0);
            }
         }
         return false;
      });
}



// ###### Generate name for file download ###################################
std::string PublicationSet::makeDownloadFileName(const char*        downloadDirectory,
                                                 const std::string& anchor,
                                                 const std::string& mimeString)
{
   std::string extension = ".data";
   if(mimeString == "application/pdf") {
      extension = ".pdf";
   }
   else if(mimeString == "application/xml") {
      extension = ".xml";
   }
   else if(mimeString == "text/html") {
      extension = ".html";
   }
   else if(mimeString == "image/svg+xml") {
      extension = ".svg";
   }
   else if(mimeString == "text/plain") {
      extension = ".txt";
   }

   if( (downloadDirectory != nullptr) && (strlen(downloadDirectory) != 0) ) {
      return (std::string)downloadDirectory + "/" + anchor + extension;
   }
   return anchor + extension;
}


// ###### Export to BibTeX ##################################################
bool PublicationSet::exportPublicationSetToBibTeX(PublicationSet* publicationSet,
                                                  const char*     fileNamePrefix,
                                                  const bool      separateFiles,
                                                  const bool      skipNotesWithISBNandISSN,
                                                  const bool      addNotesWithISBNandISSN,
                                                  const bool      addUrlCommand)
{
   FILE* fh = nullptr;
   if(!separateFiles) {
      fh = fopen(fileNamePrefix, "w");
      if(fh == nullptr) {
         fprintf(stderr, "ERROR: Unable to create BibTeX file %s!\n", fileNamePrefix);
         return false;
      }
   }

   for(size_t index = 0; index < publicationSet->size(); index++) {
      const Node* publication = publicationSet->get(index);
      if(publication->value == "Comment") {
         if(fh != nullptr) {
            Node* child = publication->child;
            if(child != nullptr) {
               fprintf(fh, "%%%s\n\n", child->value.c_str());
            }
         }
      }
      else {
         if(separateFiles) {
            char fileName[1024];
            snprintf((char*)&fileName, sizeof(fileName), "%s%s.bib", fileNamePrefix, publication->keyword.c_str());
            fh = fopen(fileName, "w");
            if(fh == nullptr) {
               fprintf(stderr, "ERROR: Unable to create BibTeX file %s!\n", fileName);
               return false;
            }
         }

         fprintf(fh, "@%s{ %s,\n", publication->value.c_str(),
                                   publication->keyword.c_str());

         bool        empty = true;
         Node*       child = publication->child;
         const Node* issn  = nullptr;
         const Node* isbn  = nullptr;
         while(child != nullptr) {
            const char* separator = empty ? "" : ",\n";

            if( (child->keyword == "title")     ||
                (child->keyword == "booktitle") ||
                (child->keyword == "series")    ||
                (child->keyword == "journal")   ||
                (child->keyword == "abstract") ) {
               fprintf(fh, "%s\t%s = \"{%s}\"", separator, child->keyword.c_str(), child->value.c_str());
               empty = false;
            }
            else if( (child->keyword == "day") ||
                     (child->keyword == "year") ) {
               fprintf(fh, "%s\t%s = \"%u\"", separator, child->keyword.c_str(), child->number);
               empty = false;
            }
            else if( (child->keyword == "month") ) {
               static const char* bibtexMonthNames[12] = {"jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"};
               if((child->number >= 1) && (child->number <= 12)) {
                  fprintf(fh, "%s\t%s = %s", separator, child->keyword.c_str(), bibtexMonthNames[child->number - 1]);
                  empty = false;
               }
            }
            else if( (child->keyword == "url") ) {
               if(addUrlCommand) {
                  fprintf(fh, "%s\t%s = \"\\url{%s}\"", separator, child->keyword.c_str(), urlToLaTeX(child->value).c_str());
               }
               else {
                  fprintf(fh, "%s\t%s = \"%s\"", separator, child->keyword.c_str(), urlToLaTeX(child->value).c_str());
               }
               empty = false;
            }
            else if( (child->keyword == "doi") ) {
               fprintf(fh, "%s\t%s = \"%s\"", separator, child->keyword.c_str(), urlToLaTeX(child->value).c_str());
               empty = false;
            }
            else if( (child->keyword == "note") ) {
               if( (skipNotesWithISBNandISSN == false) ||
                   ((strncmp(child->value.c_str(), "ISBN", 4) != 0) &&
                    (strncmp(child->value.c_str(), "ISSN", 4) != 0) &&
                    (strncmp(child->value.c_str(), "{ISBN}", 6) != 0) &&
                    (strncmp(child->value.c_str(), "{ISSN}", 6) != 0)) ) {
                  fprintf(fh, "%s\t%s = \"%s\"", separator, child->keyword.c_str(), child->value.c_str());
                  empty = false;
               }
            }
            else if( (child->keyword == "removeme") ) {
               // Skip this entry. Useful for combining BibTeXConv with "sed" filtering.
            }
            else {
               if(child->keyword == "isbn") {
                  isbn = child;
               }
               else if(child->keyword == "issn") {
                  issn = child;
               }
               fprintf(fh, "%s\t%s = \"%s\"", separator, child->keyword.c_str(), child->value.c_str());
               empty = false;
            }
            child = child->next;
         }

         if( (addNotesWithISBNandISSN) &&
             ((isbn != nullptr) || (issn != nullptr)) ) {
            const char* separator = empty ? "" : ",\n";
            if(isbn) {
               fprintf(fh, "%s\tnote = \"{ISBN} %s\"", separator, isbn->value.c_str());
            }
            else if(issn) {
               fprintf(fh, "%s\tnote = \"{ISSN} %s\"", separator, issn->value.c_str());
            }
         }

         fputs("\n}\n\n", fh);
      }

      if( (separateFiles) && (fh != nullptr) ) {
         fclose(fh);
         fh = nullptr;
      }
   }

   if( (!separateFiles) && (fh != nullptr) ) {
      fclose(fh);
   }
   return true;
}


// ###### Export to XML #####################################################
bool PublicationSet::exportPublicationSetToXML(PublicationSet* publicationSet,
                                               const char*     fileNamePrefix,
                                               const bool      separateFiles)
{
   FILE* fh = nullptr;
   if(!separateFiles) {
      fh = fopen(fileNamePrefix, "w");
      if(fh == nullptr) {
         fprintf(stderr, "ERROR: Unable to create XML file %s!\n", fileNamePrefix);
         return false;
      }
      fputs("<?xml version='1.0' encoding='UTF-8'?>\n", fh);
      fputs("<!DOCTYPE rfc PUBLIC '-//IETF//DTD RFC 2629//EN' 'http://xml.resource.org/authoring/rfc2629.dtd'>\n", fh);
   }

   for(size_t index = 0; index < publicationSet->size(); index++) {
      Node* publication = publicationSet->get(index);

      if(publication->value == "Comment") {
         if(fh != nullptr) {
            fprintf(fh, "<!-- %s -->\n\n", publication->keyword.c_str());
         }
      }
      else {
         if(separateFiles) {
            char fileName[1024];
            snprintf((char*)&fileName, sizeof(fileName), "%s%s.xml", fileNamePrefix, publication->keyword.c_str());
            fh = fopen(fileName, "w");
            if(fh == nullptr) {
               fprintf(stderr, "ERROR: Unable to create XML file %s!\n", fileName);
               return false;
            }
            fputs("<?xml version='1.0' encoding='UTF-8'?>\n", fh);
            fputs("<!DOCTYPE rfc PUBLIC '-//IETF//DTD RFC 2629//EN' 'http://xml.resource.org/authoring/rfc2629.dtd'>\n", fh);
         }

         const Node* title        = findChildNode(publication, "title");
         const Node* author       = findChildNode(publication, "author");
         const Node* year         = findChildNode(publication, "year");
         const Node* month        = findChildNode(publication, "month");
         const Node* day          = findChildNode(publication, "day");
         const Node* url          = findChildNode(publication, "url");
         const Node* urlMime      = findChildNode(publication, "url.mime");
         const Node* urlSize      = findChildNode(publication, "url.size");
         const Node* type         = findChildNode(publication, "type");
         const Node* howpublished = findChildNode(publication, "howpublished");
         const Node* booktitle    = findChildNode(publication, "booktitle");
         const Node* journal      = findChildNode(publication, "journal");
         const Node* volume       = findChildNode(publication, "volume");
         const Node* number       = findChildNode(publication, "number");
         const Node* pages        = findChildNode(publication, "pages");
         const Node* isbn         = findChildNode(publication, "isbn");
         const Node* issn         = findChildNode(publication, "issn");
         const Node* doi          = findChildNode(publication, "doi");

         if(url == nullptr) {
            fprintf(fh, "<reference anchor=\"%s\">\n",
                    labelToXMLLabel(publication->keyword).c_str());
         }
         else {
            fprintf(fh, "<reference anchor=\"%s\" target=\"%s\">\n",
                    labelToXMLLabel(publication->keyword).c_str(),
                    xmlEscapeTarget(url->value).c_str());
         }
         fputs("\t<front>\n", fh);
         if(title) {
            fprintf(fh, "\t\t<title>%s</title>\n", string2xml(title->value).c_str());
         }
         if(author) {
            for(size_t authorIndex = 0; authorIndex < author->arguments.size(); authorIndex += 3) {
               std::string familyName = author->arguments[authorIndex + 0];
               std::string givenName  = author->arguments[authorIndex + 1];
               std::string initials   = author->arguments[authorIndex + 2];
               removeBrackets(familyName);
               removeBrackets(givenName);
               removeBrackets(initials);
               fprintf(fh,
                  "\t\t<author initials=\"%s\" surname=\"%s\" fullname=\"%s\" />\n",
                  string2xml(initials).c_str(), string2xml(familyName).c_str(),
                  string2xml(givenName +
                             ((givenName != "") ? "~" : "") +
                             familyName).c_str());
            }
         }
         if(year || month || day) {
            fputs("\t\t<date ", fh);
            if(day) {
               fprintf(fh, "day=\"%u\" ", day->number);
            }
            if(month) {
               static const char* xmlMonthNames[12] = {"January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"};
               if((month->number >= 1) && (month->number <= 12)) {
                  fprintf(fh, "month=\"%s\" ", xmlMonthNames[month->number - 1]);
               }
            }
            if(year) {
               fprintf(fh, "year=\"%u\" ", year->number);
            }
            fputs("/>\n", fh);
         }
         fputs("\t</front>\n", fh);

         std::string seriesName  = "";
         std::string seriesValue = "";
         if(howpublished) {
            seriesName = howpublished->value;
         }
         if(booktitle) {
            seriesName = booktitle->value;
         }
         if(journal) {
            seriesName = journal->value;
         }
         if(type) {
            seriesName = type->value;
            if(number) {
               if(seriesValue != "") {
                  seriesValue += ", ";
               }
               seriesValue += number->value;
               number = nullptr;
            }
         }
         if(number) {
            if(seriesValue != "") {
               seriesValue += ", ";
            }
            seriesValue += "Number " + number->value;
         }
         if(volume) {
            if(seriesValue != "") {
               seriesValue += ", ";
            }
            seriesValue += "Volume " + volume->value;
         }
         if(pages) {
            if(seriesValue != "") {
               seriesValue += ", ";
            }
            seriesValue += "Pages " + pages->value;
         }
         if(issn) {
            if(seriesValue != "") {
               seriesValue += ", ";
            }
            seriesValue += "ISSN~" + issn->value;
         }
         if(isbn) {
            if(seriesValue != "") {
               seriesValue += ", ";
            }
            seriesValue += "ISBN~" + isbn->value;
         }
         if(doi) {
            if(seriesValue != "") {
               seriesValue += ", ";
            }
            seriesValue += "DOI~" + doi->value;
         }
         if((seriesName != "") || (seriesValue != "")) {
            if(seriesValue == "") {
               // This would produce an ugly space.
               seriesValue = seriesName;
               seriesName  = "";
            }
            fprintf(fh, "\t<seriesInfo name=\"%s\" value=\"%s\" />\n",
                    string2xml(seriesName).c_str(),
                    string2xml(seriesValue).c_str());
         }

         if(url) {
            std::string formatType = "";
            if(urlMime) {
               const size_t slash = urlMime->value.find("/");
               if(slash != std::string::npos) {
                  formatType = urlMime->value.substr(slash + 1, urlMime->value.size() - slash);
                  std::transform(formatType.begin(), formatType.end(), formatType.begin(),
                                 [](unsigned char c){ return (char)std::toupper(c); });
                  if(formatType == "PLAIN") {
                     formatType = "TXT";
                  }
               }
            }
            formatType = " type=\"" + formatType + "\"";

            std::string octets = "";
            if(urlSize) {
               const unsigned long long sizeBytes = strtoull(urlSize->value.c_str(), nullptr, 10);
               octets = format(" octets=\"%llu\"", sizeBytes);
            }

            fprintf(fh, "\t<format%s%s target=\"%s\" />\n",
                    formatType.c_str(), octets.c_str(),
                    xmlEscapeTarget(url->value).c_str());
         }
         fputs("</reference>\n\n", fh);
      }

      if( (separateFiles) && (fh != nullptr) ) {
         fclose(fh);
         fh = nullptr;
      }
   }

   if( (!separateFiles) && (fh != nullptr) ) {
      fclose(fh);
   }
   return true;
}


struct StackEntry {
   size_t pos;
   bool   skip;
   char   openBracket;
};

// NOTE: PublicationSet::applyTemplate() will *NOT* be thread-safe!
static unsigned int gNumber      = 0;
static unsigned int gTotalNumber = 0;


// ###### Get next action ##################################################
inline static std::string getNextAction(const char* inputString, size_t& counter)
{
   std::string result;
   if(inputString[0] == '{') {
      std::string input((const char*)&inputString[1]);
      result = extractToken(input, std::string("}"));
      if(inputString[result.size() + 1] != '}') {
         fputs("ERROR: Missing '}' in custom printing template!\n", stderr);
         exit(1);
      }
      counter += result.size() + 1;
   }
   else {
      char str[2];
      str[0] = inputString[0];
      str[1] = 0x00;
      result = std::string(str);
   }
   // fprintf(stderr,"R=<%s>\n",result.c_str());
   return result;
}


// ###### Apply printing template to publication ############################
std::string PublicationSet::applyTemplate(Node*                           publication,
                                          Node*                           prevPublication,
                                          Node*                           nextPublication,
                                          const char*                     namingTemplate,
                                          const std::string&              printingTemplate,
                                          const std::vector<std::string>& monthNames,
                                          const std::string&              nbsp,
                                          const std::string&              lineBreak,
                                          const bool                      xmlStyle,
                                          const char*                     downloadDirectory,
                                          const Mappings&                 mappings,
                                          FILE*                           fh)
{
   (void)fh;

   std::string             result;
   std::vector<StackEntry> stack;
   Node*                   child;
   Node*                   author               = nullptr;
   size_t                  authorIndex          = 0;
   size_t                  authorBegin          = std::string::npos;
   bool                    skip                 = false;
   const size_t            printingTemplateSize = printingTemplate.size();
   std::string             type                 = std::string("");

   gNumber++;
   gTotalNumber++;

   for(size_t i = 0; i < printingTemplateSize; i++) {
      if( (printingTemplate[i] == '%') && (i + 1 < printingTemplateSize) ) {
         const std::string action = getNextAction((const char*)&printingTemplate[i + 1], i);
         if(action == "label") {   // Original BibTeX label
            result += string2utf8(publication->keyword, nbsp, lineBreak, xmlStyle);
         }
         else if(action == "html-label") {   // Original BibTeX label
            result += labelToHTMLLabel(string2utf8(publication->keyword, nbsp, lineBreak, xmlStyle));
         }
         else if(action == "anchor") {   // Anchor
            if(publication->anchor != "") {
               result += string2utf8(publication->anchor, nbsp, lineBreak, xmlStyle);
            }
            else {
               skip = true;
            }
         }
         else if(action == "class") {   // Class (e.g. TechReport, InProceedings, etc.)
            result += string2utf8(publication->value, nbsp, lineBreak, xmlStyle);
         }
         else if(action == "name") {   // Name based on naming template
            size_t       p;
            size_t       begin      = 0;
            const size_t len        = strlen(namingTemplate);
            bool         inTemplate = false;
            for(p = 0; p < len; p++) {
               if(inTemplate == false) {
                  if(namingTemplate[p] == '%') {
                     inTemplate = true;
                     if(p > begin) {
                        result += string2utf8(std::string(&namingTemplate[begin], p - begin),
                                              nbsp, lineBreak, xmlStyle);
                     }
                     begin = p + 1;
                  }
               }
               else {
                  if(namingTemplate[p] == '%') {
                     result += "%";
                     inTemplate = false;
                     begin      = p + 1;
                  }
                  else if(isdigit((unsigned char)namingTemplate[p])) {
                     // Number
                  }
                  else if( (namingTemplate[p] == 'n') ||
                           (namingTemplate[p] == 'N') ) {
                     const unsigned int number =
                        (namingTemplate[p] == 'n') ? gNumber : gTotalNumber;
                     if(p == begin) {
                        result += format("%u", number);
                     }
                     else {
                        const bool   zeroPad = (namingTemplate[begin] == '0');
                        unsigned int width   = 0;
                        for(size_t k = begin; k < p; k++) {
                           width = (width * 10) + (unsigned int)(namingTemplate[k] - '0');
                           if(width > 256) {
                              fprintf(stderr, "ERROR: Bad naming template \"%s\"!\n", namingTemplate);
                              exit(1);
                           }
                        }
                        if(zeroPad) {
                           result += format("%0*u", (int)width, number);
                        }
                        else {
                           result += format("%*u", (int)width, number);
                        }
                     }
                     inTemplate = false;
                     begin      = p + 1;
                  }
                  else {
                     fprintf(stderr, "ERROR: Bad naming template \"%s\"!\n", namingTemplate);
                     exit(1);
                  }
               }
            }
            if(inTemplate) {
               fprintf(stderr, "ERROR: Bad naming template \"%s\"!\n", namingTemplate);
               exit(1);
            }
            if(begin < p) {
               result += string2utf8(&namingTemplate[begin], nbsp, lineBreak, xmlStyle);
            }
         }
         else if(action == "download-file-name") {   // Download file name
            child = findChildNode(publication, "url.mime");
            result += makeDownloadFileName(downloadDirectory, publication->keyword,
                                           (child != nullptr) ? child->value : "");
         }
         else if( (action == "a") || (action == "begin-author-loop") ) {   // Author LOOP BEGIN
            if(authorBegin != std::string::npos) {
               fputs("ERROR: Unexpected author loop begin %a -> an author loop is still open!\n", stderr);
               exit(1);
            }
            author = findChildNode(publication, "author");
            if( (author == nullptr) || (author->arguments.size() < 3) ) {
               // Publication has no authors: skip loop body cleanly
               bool   foundEnd = false;
               size_t scanPos  = i + 2;
               while(scanPos < printingTemplateSize) {
                  if(printingTemplate[scanPos] == '\\') {
                     scanPos += 2;
                  }
                  else if( (printingTemplate[scanPos] == '%') &&
                           (scanPos + 1 < printingTemplateSize) ) {
                     const std::string loopAction =
                        getNextAction((const char*)&printingTemplate[scanPos + 1], scanPos);
                     if( (loopAction == "A") || (loopAction == "end-author-loop") ) {
                        i        = scanPos;
                        foundEnd = true;
                        break;
                     }
                     scanPos += 2;
                  }
                  else {
                     scanPos++;
                  }
               }
               if(!foundEnd) {
                  fputs("ERROR: Missing %A / %{end-author-loop} in custom printing template!\n", stderr);
                  exit(1);
               }
               author      = nullptr;
               authorIndex = 0;
               authorBegin = std::string::npos;
               if(!stack.empty()) {
                  skip = true;
               }
            }
            else {
               authorIndex = 0;
               authorBegin = i;
            }
         }
         else if(action == "author-initials") {   // Current author given name initials
            if(author) {
               std::string initials = author->arguments[authorIndex + 2];
               removeBrackets(initials);
               if(initials != "") {
                  result += string2utf8(initials, nbsp, lineBreak, xmlStyle);
               }
               else {
                  skip = true;
               }
            }
            else {
               skip = true;
            }
         }
         else if( (action == "author-given-name") ||
                  (action == "author-give-name") ) {   // Current author given name
            if(action == "author-give-name") {
               fputs("WARNING: author-give-name is deprecated, use author-given-name instead!\n", stderr);
            }
            if(author) {
               std::string givenName = author->arguments[authorIndex + 1];
               removeBrackets(givenName);
               if(givenName != "") {
                  result += string2utf8(givenName, nbsp, lineBreak, xmlStyle);
               }
               else {
                  skip = true;
               }
            }
            else {
               skip = true;
            }
         }
         else if(action == "author-family-name") {   // Current author family name
            if(author) {
               std::string familyName = author->arguments[authorIndex + 0];
               removeBrackets(familyName);
               result += string2utf8(familyName, nbsp, lineBreak, xmlStyle);
            }
            else {
               skip = true;
            }
         }
         else if( (action.substr(0, 3) == "is?") ||
                  (action.substr(0, 7) == "is-not?") ||
                  (action.substr(0, 13) == "is-less-than?") ||
                  (action.substr(0, 22) == "is-less-than-or-equal?") ||
                  (action.substr(0, 16) == "is-greater-than?") ||
                  (action.substr(0, 25) == "is-greater-than-or-equal?") ) {   // IS string
            if(stack.empty()) {
               fprintf(stderr, "ERROR: Conditional placeholder '%%{%s}' outside block in custom printing template!\n",
                       action.c_str());
               exit(1);
            }
            StackEntry        entry         = stack.back();
            const std::string writtenString = result.substr(entry.pos);

            if(skip == true) {
               // Text will already be skipped ...
            }
            else if(action.substr(0, 3) == "is?") {
               const std::string comparisonString = action.substr(3);
               skip = ! (writtenString == comparisonString);
            }
            else if(action.substr(0, 7) == "is-not?") {
               const std::string comparisonString = action.substr(7);
               skip = ! (writtenString != comparisonString);
            }
            else if(action.substr(0, 13) == "is-less-than?") {
               const std::string comparisonString = action.substr(13);
               skip = ! (writtenString < comparisonString);
            }
            else if(action.substr(0, 22) == "is-less-than-or-equal?") {
               const std::string comparisonString = action.substr(22);
               skip = ! (writtenString <= comparisonString);
            }
            else if(action.substr(0, 16) == "is-greater-than?") {
               const std::string comparisonString = action.substr(16);
               skip = ! (writtenString > comparisonString);
            }
            else if(action.substr(0, 25) == "is-greater-than-or-equal?") {
               const std::string comparisonString = action.substr(25);
               skip = ! (writtenString >= comparisonString);
            }

            result.erase(entry.pos);   // Remove the written "test" string.
         }
         else if(action == "is-first-author?") {       // IS first author
            if(skip == false) {
               skip = ! ((author != nullptr) && (authorIndex == 0));
            }
         }
         else if(action == "is-not-first-author?") {   // IS NOT first author
            if(skip == false) {
               skip = ! ((author != nullptr) && (authorIndex > 0));
            }
         }
         else if(action == "is-last-author?") {        // IS last author
            if(skip == false) {
               skip = ! ((author != nullptr) && (authorIndex + 3 >= author->arguments.size()));
            }
         }
         else if(action == "is-not-last-author?") {    // IS NOT last author
            if(skip == false) {
               skip = ! ((author != nullptr) && (authorIndex + 3 < author->arguments.size()));
            }
         }
         else if( (action == "A") || (action == "end-author-loop") ) {   // Author LOOP END
            if(authorBegin == std::string::npos) {
               fputs("ERROR: Unexpected author loop end %A -> %a author loop begin needed first!\n", stderr);
               exit(1);
            }
            authorIndex += 3;
            if( (author != nullptr) && (authorIndex < author->arguments.size()) ) {
               i = authorBegin;
            }
            else {
               author      = nullptr;
               authorIndex = 0;
               authorBegin = std::string::npos;
            }
         }
         else if(action == "year") {   // Year
            child = findChildNode(publication, "year");
            if(child) { result += string2utf8(child->value, nbsp, lineBreak, xmlStyle); } else { skip = true; }
         }
         else if(action == "month-name") {   // Month as name
            child = findChildNode(publication, "month");
            if(child) {
               if( (child->number >= 1) && (child->number <= 12) ) {
                  result += string2utf8(monthNames[child->number - 1], nbsp, lineBreak, xmlStyle);
               } else { skip = true; }
            } else { skip = true; }
         }
         else if(action == "month-number") {   // Month as number
            child = findChildNode(publication, "month");
            if(child) {
               char month[16];
               snprintf((char*)&month, sizeof(month), "%d", child->number);
               result += string2utf8(month, nbsp, lineBreak, xmlStyle);
            } else { skip = true; }
         }
         else if(action == "day") {   // Day
            child = findChildNode(publication, "day");
            if(child) {
               char day[16];
               snprintf((char*)&day, sizeof(day), "%d", child->number);
               result += string2utf8(day, nbsp, lineBreak, xmlStyle);
            } else { skip = true; }
         }
         else if(action == "$") {   // Publisher
            child = findChildNode(publication, "publisher");
            if(child) { result += string2utf8(child->value, nbsp, lineBreak, xmlStyle); } else { skip = true; }
         }
         else if(action == "isbn") {   // ISBN
            child = findChildNode(publication, "isbn");
            if(child) { result += string2utf8("ISBN~" + child->value, nbsp, lineBreak, xmlStyle); } else { skip = true; }
         }
         else if(action == "issn") {   // ISSN
            child = findChildNode(publication, "issn");
            if(child) { result += string2utf8("ISSN~" + child->value, nbsp, lineBreak, xmlStyle); } else { skip = true; }
         }
         else if(action == "content-language") {   // Content Language
            child = findChildNode(publication, "content-language");
            if(child == nullptr) {   // No content language -> try same as "language" instead:
               child = findChildNode(publication, "language");
            }
            if(child) { result += string2utf8(child->value, nbsp, lineBreak, xmlStyle); } else { skip = true; }
         }
         else if(action == "xml-language") {   // Language
            child = findChildNode(publication, "language");
            if(child) {
               const char* language = getXMLLanguageFromLaTeX(child->value.c_str());
               if(language != nullptr) {
                  result += std::string(language);
               } else { skip = true; }
            } else { skip = true; }
         }
         else if( (action == "doi")  ||
                  (action == "url")  ||
                  (action == "urn")  ||
                  (action == "file") ||
                  (action == "repository") ) {   // DOI, URL, URN, file, or repository
            child = findChildNode(publication, action.c_str());
            if(child) { result += string2utf8(child->value, "", "", xmlStyle); } else { skip = true; }
         }
         else if(action == "how-published") {   // HowPublished DEPRECATED, use howpublished!
            fputs("WARNING: how-published is deprecated, use howpublished instead!\n", stderr);
            child = findChildNode(publication, "howpublished");
            if(child) { result += string2utf8(child->value, nbsp, lineBreak, xmlStyle); } else { skip = true; }
         }
         else if(action == "url-md5") {   // MD5; DEPRECATED, use url.md5!
            fputs("WARNING: url-md5 is deprecated, use url.md5 instead!\n", stderr);
            child = findChildNode(publication, "url.md5");
            if(child) { result += string2utf8(child->value, nbsp, lineBreak, xmlStyle); } else { skip = true; }
         }
         else if(action == "url-mime") {   // URL mime type; DEPRECATED, use url.mime!
            fputs("WARNING: url-mime is deprecated, use url.mime instead!\n", stderr);
            child = findChildNode(publication, "url.mime");
            if(child) { result += string2utf8(child->value, nbsp, lineBreak, xmlStyle); } else { skip = true; }
         }
         else if( (action == "url.type") || (action == "url-type") ) {
            if(action == "url-type") {
               fputs("WARNING: url-type is deprecated, use url.type instead!\n", stderr);
            }
            child = findChildNode(publication, "url.mime");
            if(child) {
               if(child->value == "application/pdf") {
                  result += "PDF";
               }
               else if(child->value == "application/xml") {
                  result += "XML";
               }
               else if(child->value == "text/html") {
                  result += "HTML";
               }
               else if(child->value == "text/plain") {
                  result += "TXT";
               }
               else if(child->value == "image/svg+xml") {
                  result += "SVG";
               }
               else {
                  result += child->value;
               }
            } else { skip = true; }
         }
         else if( (hasPrefix(action, "url.size.", type)) ||
                  (hasPrefix(action, "url-size-", type)) ) {   // URL size
            if(hasPrefix(action, "url-size-", type)) {
               fputs("WARNING: url-size-* is deprecated, use url.size.* instead!\n", stderr);
            }
            std::transform(type.begin(), type.end(), type.begin(),
                           [](unsigned char c){ return (char)std::tolower(c); });
            child = findChildNode(publication, "url.size");
            if( (child) && (atoll(child->value.c_str()) != 0) ) {
               double divisor;
               if(type == "b") {
                  divisor = 1.0;
               }
               else if(type == "kib") {
                  divisor = 1024.0;
               }
               else if(type == "mib") {
                  divisor = 1024.0 * 1024.0;
               }
               else if(type == "gib") {
                  divisor = 1024.0 * 1024.0 * 1024.0;
               }
               else {
                  fprintf(stderr, "ERROR: Unexpected unit '%s' for url.size.UNIT!\n", type.c_str());
                  exit(1);
               }
               result += string2utf8(format("%1.0f", ceil(atoll(child->value.c_str()) / divisor)), nbsp, lineBreak, xmlStyle);
            }
            else { skip = true; }
         }
         else if(action == "note") {   // Note
            child = findChildNode(publication, "note");
            if(child) {
               if( (strncmp(child->value.c_str(), "ISBN", 4) == 0) ||
                   (strncmp(child->value.c_str(), "ISSN", 4) == 0) ||
                   (strncmp(child->value.c_str(), "{ISBN}", 6) == 0) ||
                   (strncmp(child->value.c_str(), "{ISSN}", 6) == 0) ) {
                  skip = true;
               }
               else {
                  result += string2utf8(child->value, nbsp, lineBreak, xmlStyle);
               }
            } else { skip = true; }
         }
         else if(action == "%") {   // %
            result += '%';
         }
         else if( (hasPrefix(action, "begin-subdivision-",  type)) ||
                  (hasPrefix(action, "within-subdivision-", type)) ||
                  (hasPrefix(action, "end-subdivision-",    type)) ) {   // Begin/Within/End of subdivision
            if( (type != "day") && (type != "month") && (type != "year") ) {
               fprintf(stderr, "ERROR: Unexpected %% placeholder '%s' in subdivision part of custom printing template!\n",
                       action.c_str());
               exit(1);
            }
            child = findChildNode(publication, type.c_str());
            if(child == nullptr) {
               skip = true;
            }
            else if(skip == false) {
               const bool begin = !sameSubdivision(prevPublication, publication, type);
               const bool end   = !sameSubdivision(publication, nextPublication, type);
               switch(action[0]) {
                  case 'b':
                     skip = !begin;
                   break;
                  case 'w':
                     skip = (begin || end);
                   break;
                  case 'e':
                     skip = !end;
                   break;
               }
            }
         }
         else if( (action == "custom-1") ||
                  (action == "custom-2") ||
                  (action == "custom-3") ||
                  (action == "custom-4") ||
                  (action == "custom-5") ||
                  (action == "custom-6") ||
                  (action == "custom-7") ||
                  (action == "custom-8") ||
                  (action == "custom-9") ) {   // Custom #1..9
            const unsigned int id = action[action.size() - 1] - '1';
            if(publication->custom[id] != "") {
               result += string2utf8(publication->custom[id], nbsp, lineBreak, xmlStyle);
            }
            else {
               skip = true;
            }
         }
         else if( (action == "custom-1-as-is") ||
                  (action == "custom-2-as-is") ||
                  (action == "custom-3-as-is") ||
                  (action == "custom-4-as-is") ||
                  (action == "custom-5-as-is") ||
                  (action == "custom-6-as-is") ||
                  (action == "custom-7-as-is") ||
                  (action == "custom-8-as-is") ||
                  (action == "custom-9-as-is") ) {
            const unsigned int id = action[7] - '1';
            if(publication->custom[id] != "") {
               result += publication->custom[id];
            }
            else {
               skip = true;
            }
         }
         else if(action.substr(0, 4) == "map:") {   // Map from mappings
            if(stack.empty()) {
               fprintf(stderr, "ERROR: Mapping placeholder '%%{%s}' outside block in custom printing template!\n",
                       action.c_str());
               exit(1);
            }
            const std::string   mappingName(action.substr(4));
            const MappingEntry* mappingEntry = mappings.findMapping(mappingName);
            if(mappingEntry == nullptr) {
               fprintf(stderr, "ERROR: Mapping \"%s\" does not exist! Forgot parameter \"--mapping %s:mapping_file:key_column:value_column\"?\n",
                       mappingName.c_str(), mappingName.c_str());
               exit(1);
            }
            if(skip == false) {
               StackEntry  entry = stack.back();
               std::string value;
               std::string key   = result.substr(entry.pos);
               const std::string processedNbsp = processBackslash(nbsp);
               if(processedNbsp != "") {
                  replaceAll(key, processedNbsp, " ");
               }
               if( (nbsp != "") && (nbsp != processedNbsp) ) {
                  replaceAll(key, nbsp, " ");
               }
               skip = !mappings.map(mappingEntry, key, value);
               if(!skip) {
                  result.erase(entry.pos);   // Remove the written key string.
                  result += value;
               }
            }
         }
         else if(action == "exec") {   // Execute command and pipe in the result
            if(stack.empty()) {
               fputs("ERROR: Placeholder '%{exec}' outside block in custom printing template!\n", stderr);
               exit(1);
            }
            StackEntry        entry = stack.back();
            const std::string call  = result.substr(entry.pos);

            if(skip != true) {
               result.erase(entry.pos);   // Remove the written "exec" string.

               FILE* pipe = popen(call.c_str(), "r");
               if(pipe == nullptr) {
                  fprintf(stderr, "Unable to run %s!\n", call.c_str());
                  exit(1);
               }

               skip = true;
               char   buffer[16384];
               size_t inputBytes;
               while( (inputBytes = fread((char*)&buffer, 1, sizeof(buffer) - 1, pipe)) > 0 ) {
                  buffer[inputBytes] = 0x00;
                  result += buffer;
                  skip = false;
               }
               if(ferror(pipe)) {
                  pclose(pipe);
                  fprintf(stderr, "Reading from run of %s failed!\n", call.c_str());
                  exit(1);
               }

               const int returnCode = pclose(pipe);
               if(returnCode != 0) {
                  fprintf(stderr, "Run of %s failed with code %d!\n", call.c_str(), returnCode);
                  exit(1);
               }
            }
         }
         else {
            child = findChildNode(publication, action.c_str());
            if(child) { result += string2utf8(child->value, nbsp, lineBreak, xmlStyle); } else { skip = true; }
         }
         i++;
      }
      else if( (printingTemplate[i] == '\\') && (i + 1 < printingTemplateSize) ) {
         switch(printingTemplate[i + 1]) {
            case 'n':
               result += '\n';
             break;
            case 't':
               result += '\t';
             break;
            default:
               result += printingTemplate[i + 1];
             break;
         }
         i++;
      }
      else if( (printingTemplate[i] == '[') ||
               (printingTemplate[i] == '(') ) {
         if(stack.empty()) {
            skip = false;   // Up to now, everything will be accepted
         }
         struct StackEntry entry = { result.size(), skip, printingTemplate[i] };
         stack.push_back(entry);
      }
      else if( (printingTemplate[i] == ']') ||
               (printingTemplate[i] == ')') ) {
         if(!stack.empty()) {
            StackEntry entry = stack.back();
            stack.pop_back();
            const char expectedClose = (entry.openBracket == '[') ? ']' : ')';
            if(printingTemplate[i] != expectedClose) {
               fprintf(stderr,
                       "ERROR: Mismatched '%c' for '%c' in custom printing template!\n",
                       printingTemplate[i], entry.openBracket);
               exit(1);
            }
            if(skip == true) {
               result.erase(entry.pos);
               if(printingTemplate[i] == ']') {
                  skip = entry.skip;
               }
            }
         }
         else {
            fprintf(stderr, "ERROR: Unexpected '%c' in custom printing template!\n",
                    printingTemplate[i]);
            exit(1);
         }
      }
      else if(printingTemplate[i] == '|') {
         if(!stack.empty()) {
            StackEntry entry = stack.back();
            stack.pop_back();
            // ====== Failed (while outer block is active) => try alternative
            if( (skip == true) && (entry.skip == false) ) {
               result.erase(entry.pos);
               skip = entry.skip;
               stack.push_back(entry);
            }
            // ====== Successful (or outer block already skipping) => skip alternative(s)
            else {
               if(entry.skip == true) {
                  result.erase(entry.pos);
               }
               skip = entry.skip;
               std::vector<char> bracketStack;
               bracketStack.push_back(entry.openBracket);
               for(i++; i < printingTemplateSize; i++) {
                  if(printingTemplate[i] == '\\') {
                     i++;
                  }
                  else if( (printingTemplate[i] == '%') &&
                           (i + 1 < printingTemplateSize) ) {
                     getNextAction((const char*)&printingTemplate[i + 1], i);
                     i++;
                  }
                  else {
                     if( (printingTemplate[i] == '[') ||
                         (printingTemplate[i] == '(') ) {
                        bracketStack.push_back(printingTemplate[i]);
                     }
                     else if( (printingTemplate[i] == ']') ||
                              (printingTemplate[i] == ')') ) {
                        const char expectedClose =
                           (bracketStack.back() == '[') ? ']' : ')';
                        if(printingTemplate[i] != expectedClose) {
                           fprintf(stderr,
                                   "ERROR: Mismatched '%c' for '%c' in custom printing template!\n",
                                   printingTemplate[i], bracketStack.back());
                           exit(1);
                        }
                        bracketStack.pop_back();
                        if(bracketStack.empty()) {
                           break;
                        }
                     }
                  }
               }
               if(!bracketStack.empty()) {
                  const char missingClose =
                     (bracketStack.back() == '[') ? ']' : ')';
                  fprintf(stderr,
                          "ERROR: Missing '%c' in custom printing template!\n",
                          missingClose);
                  exit(1);
               }
            }
         }
         else {
            fputs("ERROR: Unexpected '|' in custom printing template!\n", stderr);
            exit(1);
         }
      }
      else {
         std::string character = "";

         if( ( (((unsigned char)printingTemplate[i]) & 0xE0) == 0xC0 ) &&
             (i + 1 < printingTemplateSize) ) {
            // Two-byte UTF-8 character
            character += printingTemplate[i];
            character += printingTemplate[++i];
         }
         else if( ( (((unsigned char)printingTemplate[i]) & 0xF0) == 0xE0 ) &&
                  (i + 2 < printingTemplateSize) ) {
            // Three-byte UTF-8 character
            character += printingTemplate[i];
            character += printingTemplate[++i];
            character += printingTemplate[++i];
         }
         else if( ( (((unsigned char)printingTemplate[i]) & 0xF8) == 0xF0 ) &&
                  (i + 3 < printingTemplateSize) ) {
            // Four-byte UTF-8 character
            character += printingTemplate[i];
            character += printingTemplate[++i];
            character += printingTemplate[++i];
            character += printingTemplate[++i];
         }
         else if( (((unsigned char)printingTemplate[i]) & 0x80) == 0 ) {
            // Regular 1-byte character
            character += printingTemplate[i];
         }
         else {
            // Invalid!
         }

         // Add current character. We may *not* use XML style encoding here,
         // since the character may be itself part of XML tags!
         result += string2utf8(character, nbsp);
      }
   }
   return result;
}


// ###### Export to custom ##################################################
bool PublicationSet::exportPublicationSetToCustom(PublicationSet*                 publicationSet,
                                                  const char*                     namingTemplate,
                                                  const std::string&              customPrintingHeader,
                                                  const std::string&              customPrintingTrailer,
                                                  const std::string&              printingTemplate,
                                                  const std::vector<std::string>& monthNames,
                                                  const std::string&              nbsp,
                                                  const std::string&              lineBreak,
                                                  const bool                      xmlStyle,
                                                  const char*                     downloadDirectory,
                                                  const Mappings&                 mappings,
                                                  FILE*                           fh)
{
   Node* publication = nullptr;
   gNumber           = 0;
   for(size_t index = 0; index < publicationSet->size(); index++) {
      // ====== Get prev, current and next publications =====================
      if(publicationSet->get(index)->value == "Comment") {
         continue;
      }
      Node* prevPublication = publication;
      publication = publicationSet->get(index);
      size_t nextPublicationIndex = 1;
      Node* nextPublication = (index + nextPublicationIndex < publicationSet->size()) ? publicationSet->get(index + nextPublicationIndex) : nullptr;
      while( (nextPublication != nullptr) && (nextPublication->value == "Comment") ) {
         nextPublicationIndex++;
         nextPublication = (index + nextPublicationIndex < publicationSet->size()) ? publicationSet->get(index + nextPublicationIndex) : nullptr;
      }

      const std::string result = applyTemplate(publication, prevPublication, nextPublication,
                                               namingTemplate,
                                               printingTemplate,
                                               monthNames, nbsp, lineBreak, xmlStyle,
                                               downloadDirectory,
                                               mappings,
                                               fh);

      fputs(string2utf8(processBackslash(customPrintingHeader), nbsp).c_str(), fh);
      fputs(result.c_str(), fh);
      fputs(string2utf8(processBackslash(customPrintingTrailer), nbsp).c_str(), fh);
   }

   return true;
}
