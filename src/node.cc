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

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <assert.h>
#include <ctype.h>

#include <vector>

#include "node.h"
#include "unification.h"
#include "stringhandling.h"


// ###### Allocate node #####################################################
static Node* createNode(const char* label)
{
   Node* node = new Node;
   if(node == nullptr) {
      yyerror("out of memory");
   }
   node->keyword  = (label != nullptr) ? label : "";
   node->number   = 0;
   node->prev     = nullptr;
   node->next     = nullptr;
   node->child    = nullptr;
   node->priority = 0;
   return node;
}


// ###### Free nodes ########################################################
void freeNode(Node* node)
{
   Node* next;
   Node* child;
   Node* nextChild;

   while(node != nullptr) {
      next = node->next;
      child = node->child;
      while(child != nullptr) {
         nextChild = child->next;
         delete child;
         child = nextChild;
      }
      delete node;
      node = next;
   }
}


// ###### Count nodes in chain ##############################################
size_t countNodes(const Node* node)
{
   size_t count = 0;
   while(node != nullptr) {
      count++;
      node = node->next;
   }
   return count;
}


// ###### Dump nodes ########################################################
void dumpNode(Node* node)
{
   Node* child;

   puts("---- DUMP ----");
   while(node != nullptr) {
      printf("[%s] %s:\n", node->value.c_str(), node->keyword.c_str());
      child = node->child;
      while(child != nullptr) {
         printf("\t%s = %s\n", child->keyword.c_str(), child->value.c_str());
         child = child->next;
      }
      node = node->next;
   }
   puts("--------------");
}


// ###### Find node #########################################################
Node* findNode(Node* node, const char* keyword)
{
   if(keyword == nullptr) {
      return nullptr;
   }
   const std::string keywordToFind(keyword);

   while(node != nullptr) {
      if( (node->value != "Comment") && (node->keyword == keywordToFind) ) {
         return node;
      }
      node = node->next;
   }
   return nullptr;
}


// ###### Find child node ###################################################
Node* findChildNode(Node* node, const char* childKeyword)
{
   if( (node == nullptr) || (childKeyword == nullptr) ) {
      return nullptr;
   }
   Node*             child;
   const std::string keywordToFind(childKeyword);

   child = node->child;
   while(child != nullptr) {
      if(child->keyword == keywordToFind) {
         return child;
      }
      child = child->next;
   }
   return nullptr;
}


// ###### Count child nodes #################################################
size_t countChildNodes(const Node* node, const char* childKeyword)
{
   if( (node == nullptr) || (childKeyword == nullptr) ) {
      return 0;
   }
   const Node*       child;
   const std::string keywordToFind(childKeyword);
   size_t            count = 0;

   child = node->child;
   while(child != nullptr) {
      if(child->keyword == keywordToFind) {
         count++;
      }
      child = child->next;
   }
   return count;
}


// ###### Make publication collection #######################################
Node* makePublicationCollection(Node* node1, Node* node2)
{
   if(node1 == nullptr) {
      return node2;
   }

   // ====== If there is already an existing node, clear and use it =========
   if(node1->value != "Comment") {
      Node* n = node2;
      while(n != nullptr) {
         if( (n->value != "Comment") && (n->keyword == node1->keyword) ) {

            const Node* oldTitle = findChildNode(node1, "title");
            Node*       newTitle = findChildNode(n, "title");
            if( (oldTitle != nullptr) && (newTitle != nullptr) && (oldTitle->value != newTitle->value) ) {
               fprintf(stderr, "NOTE: Duplicate entry %s; keeping the old title but updating the rest!\nOld = \"%s\"\nNew = \"%s\"\n",
                       n->keyword.c_str(),
                       oldTitle->value.c_str(),
                       newTitle->value.c_str());
               newTitle->value = oldTitle->value;
            }
            else {
               fprintf(stderr, "NOTE: Duplicate entry %s, only keeping the latest one!\n",
                       n->keyword.c_str());
            }

            // node1 is old. Remove its contents, but reuse it for newer data.
            freeNode(node1->child);
            node1->value = n->value;
            node1->child = n->child;
            n->child     = nullptr;

            // Get rid of old node n.
            if(n->prev) {
               n->prev->next = n->next;
            }
            if(n->next) {
               n->next->prev = n->prev;
               if(n == node2) {
                  node2 = n->next;
               }
            }
            else {
               if(n == node2) {
                  node2 = nullptr;
               }
            }
            delete n;

            break;
         }
         n = n->next;
      }
   }

   // ====== Add a new node =================================================
   node1->prev = nullptr;
   if(node2) {
      node2->prev = node1;
   }
   node1->next = node2;
   return node1;
}


// ###### Node comparison function ##########################################
int nodeComparisonFunction(const void* node1ptr, const void* node2ptr)
{
   const Node* node1 = *((const Node* const*)node1ptr);
   const Node* node2 = *((const Node* const*)node2ptr);
   if(node1->priority > node2->priority) {
      return -1;
   }
   else if(node1->priority < node2->priority) {
      return 1;
   }
   if(node1->keyword < node2->keyword) {
      return -1;
   }
   else if(node1->keyword > node2->keyword) {
      return 1;
   }
   return 0;
}


// ###### Sort children of node #############################################
static void sortChildren(Node* node)
{
   Node* child = node->child;
   if(child) {
      const size_t       children = countNodes(child);
      std::vector<Node*> sortedChildrenSet(children);
      size_t             i = 0;
      while(child != nullptr) {
         sortedChildrenSet[i++] = child;
         child = child->next;
      }

      qsort(sortedChildrenSet.data(), children, sizeof(Node*), nodeComparisonFunction);

      for(i = 0; i < children; i++) {
         if(i < children - 1) {
            sortedChildrenSet[i]->next = sortedChildrenSet[i + 1];
         }
         else {
            sortedChildrenSet[i]->next = nullptr;
         }
         if(i > 0) {
            sortedChildrenSet[i]->prev = sortedChildrenSet[i - 1];
         }
         else {
            sortedChildrenSet[i]->prev = nullptr;
         }
      }
      node->child = sortedChildrenSet[0];
   }
}


// ###### Find existing or create new child node ############################
Node* addOrUpdateChildNode(Node* node, const char* childKeyword, const char* value)
{
   Node* child = findChildNode(node, childKeyword);
   if(child == nullptr) {
      child = makePublicationInfoItem(childKeyword, value);
      assert(child != nullptr);
      child->next = node->child;
      if(node->child != nullptr) {
         node->child->prev = child;
      }
      node->child = child;
      sortChildren(node);
   }
   else {
      child->value = value;
      if(child->value == "") {
         child->keyword  = "removeme";
         child->priority = 0;
         sortChildren(node);
      }
   }
   return child;
}


// ###### Check number of occurrences for a field ###########################
static bool requiresField(const Node* publication,
                          const char* field,
                          const size_t minimum,
                          const size_t maximum)
{
   const size_t count = countChildNodes(publication, field);
   if(count < minimum) {
      fprintf(stderr, "WARNING: Entry %s has no \"%s\" section!\n",
              publication->keyword.c_str(),
              field);
      return false;
   }
   else if(count > maximum) {
      fprintf(stderr, "WARNING: Entry %s has %u \"%s\" sections!\n",
              publication->keyword.c_str(),
              (unsigned int)count, field);
      return false;
   }
   return true;
}


// ###### Make publication ##################################################
Node* makePublication(const char* type, const char* label, Node* publicationInfo)
{
   Node* publication;
   if(strcmp(type, "Comment") != 0) {
      publication = createNode(label);
   }
   else {
      static unsigned int commentLabel = 0;
      char                commentLabelString[16];
      snprintf((char*)&commentLabelString, sizeof(commentLabelString),
               "%u", ++commentLabel);
      publication = createNode(commentLabelString);
   }

   publication->child = publicationInfo;
   publication->value = type;

   sortChildren(publication);

   if(publication->value != "Comment") {
      requiresField(publication, "title",        1, 1);
      requiresField(publication, "author",       1, 1);
      requiresField(publication, "year",         1, 1);
      requiresField(publication, "isbn",         0, 1);
      requiresField(publication, "issn",         0, 1);
      requiresField(publication, "doi",          0, 1);
      requiresField(publication, "url",          0, 1);
      requiresField(publication, "url.size",     0, 1);
      requiresField(publication, "url.mime",     0, 1);
      requiresField(publication, "url.md5",      0, 1);
      requiresField(publication, "url.checked",  0, 1);
      requiresField(publication, "urn",          0, 1);
      requiresField(publication, "pages",        0, 1);
      requiresField(publication, "numpages",     0, 1);
      requiresField(publication, "day",          0, 1);
      requiresField(publication, "month",        0, 1);
      requiresField(publication, "address",      0, 1);
      requiresField(publication, "location",     0, 1);
      requiresField(publication, "note",         0, 1);
      requiresField(publication, "howpublished", 0, 1);
      requiresField(publication, "publisher",    0, 1);
      requiresField(publication, "school",       0, 1);
      requiresField(publication, "institution",  0, 1);
      requiresField(publication, "type",         0, 1);
      requiresField(publication, "number",       0, 1);
      requiresField(publication, "issue",        0, 1);
      requiresField(publication, "volume",       0, 1);
      requiresField(publication, "abstract",     0, 1);
      requiresField(publication, "keywords",     0, 1);
      if(publication->value == "Article") {
         requiresField(publication, "journal", 1, 1);
      }
      else if(publication->value == "Book") {
         requiresField(publication, "publisher", 1, 1);
      }
      else if(publication->value == "InProceedings") {
         requiresField(publication, "booktitle", 1, 1);
      }
      else if(publication->value == "TechReport") {
         requiresField(publication, "institution", 1, 1);
      }
      else if(publication->value == "Online") {
         requiresField(publication, "url", 1, 1);
      }

      Node* author = findChildNode(publication, "author");
      if(author != nullptr) {
         unifyAuthor(publication, author);
      }

      Node* booktitle = findChildNode(publication, "booktitle");
      if(booktitle != nullptr) {
         unifyBookTitle(publication, booktitle);
      }
      Node* howPublished = findChildNode(publication, "howpublished");
      if(howPublished != nullptr) {
         unifyBookTitle(publication, howPublished);
      }
      Node* journal = findChildNode(publication, "journal");
      if(journal != nullptr) {
         unifyBookTitle(publication, journal);   // Same as for booktitle!
      }
      Node* pages = findChildNode(publication, "pages");
      if(pages != nullptr) {
         unifyPages(publication, pages);
      }
      Node* numpages = findChildNode(publication, "numpages");
      if(numpages != nullptr) {
         unifyNumPages(publication, numpages);
      }

      Node* isbn = findChildNode(publication, "isbn");
      if(isbn != nullptr) {
         unifyISBN(publication, isbn);
      }
      Node* issn = findChildNode(publication, "issn");
      if(issn != nullptr) {
         unifyISSN(publication, issn);
      }

      Node* year  = findChildNode(publication, "year");
      Node* month = findChildNode(publication, "month");
      Node* day   = findChildNode(publication, "day");
      if( (year != nullptr) || (month != nullptr) || (day != nullptr) ) {
         unifyDate(publication, year, month, day);
      }

      Node* url = findChildNode(publication, "url");
      if(url != nullptr) {
         unifyURL(publication, url);
      }
   }

   return publication;
}


// ###### Make publication info #############################################
Node* makePublicationInfo(Node* node1, Node* node2)
{
   if(node1 != nullptr) {
      node1->prev = nullptr;
      if(node2 != nullptr) {
         node2->prev = node1;
         node1->next = node2;
      }
      return node1;
   }
   else {
      if(node2 != nullptr) {
         node2->prev = nullptr;
      }
      return node2;
   }
}


// ###### Make publication info item ########################################
Node* makePublicationInfoItem(const char* keyword, const char* value)
{
   Node*        node          = createNode("PublicationInfoItem");
   const size_t keywordLength = strlen(keyword);
   std::string  keywordString(keywordLength, '\0');

   // ====== Create new entry ===============================================
   for(size_t i = 0; i < keywordLength; i++) {
      keywordString[i] = (char)tolower((unsigned char)keyword[i]);
   }

   node->keyword = keywordString;
   node->value   = value;

   if(node->keyword != "comment") {
      // ------ Remove brackets ------------------------------
      // Exception: Brackets must remain for author string,
      //            e.g. "{ETSI}"!
      if( (node->keyword != "author") ) {
         removeBrackets(node->value);
         trim(node->value);
      }

      // ====== Set priorities for well-known keyword fields ================
      if(node->value == "") {   // Empty content -> This item is useless
         node->keyword = "removeme";
      }

      // ====== Author and title ============================================
      else if(node->keyword == "author") {
         node->priority = 255;
      }
      else if(node->keyword == "title") {
         node->priority = 254;
      }
      else if(node->keyword == "subtitle") {
         node->priority = 253;
      }

      // ====== Publication details =========================================
      else if(node->keyword == "howpublished") {
         node->priority = 252;
      }
      else if(node->keyword == "booktitle") {
         node->priority = 251;
      }
      else if(node->keyword == "series") {
         node->priority = 250;
      }
      else if(node->keyword == "journal") {
         node->priority = 249;
      }
      else if(node->keyword == "type") {
         node->priority = 248;
      }
      else if(node->keyword == "volume") {
         node->priority = 247;
      }
      else if(node->keyword == "issue") {
         node->priority = 246;
      }
      else if(node->keyword == "number") {
         node->priority = 245;
      }
      else if(node->keyword == "edition") {
         node->priority = 244;
      }
      else if(node->keyword == "editor") {
         node->priority = 243;
      }
      else if(node->keyword == "pages") {
         node->priority = 242;
      }
      else if(node->keyword == "numpages") {
         node->priority = 241;
      }

      // ====== Publication date ============================================
      else if(node->keyword == "day") {
         node->priority = 239;
      }
      else if(node->keyword == "month") {
         node->priority = 238;
      }
      else if(node->keyword == "year") {
         node->priority = 237;
      }
      else if(node->keyword == "date") {
         node->priority = 236;
      }

      // ====== Publisher details ===========================================
      else if(node->keyword == "organization") {
         node->priority = 235;
      }
      else if(node->keyword == "school") {
         node->priority = 234;
      }
      else if(node->keyword == "institution") {
         node->priority = 233;
      }
      else if(node->keyword == "location") {
         node->priority = 232;
      }
      else if(node->keyword == "publisher") {
         node->priority = 231;
      }
      else if(node->keyword == "address") {
         node->priority = 230;
      }

      // ====== Further details =============================================
      else if(node->keyword == "language") {
         node->priority = 226;
      }
      else if(node->keyword == "content-language") {
         node->priority = 225;
      }
      else if(node->keyword == "isbn") {
         node->priority = 224;
      }
      else if(node->keyword == "issn") {
         node->priority = 223;
      }
      else if(node->keyword == "urn") {
         node->priority = 222;
      }
      else if(node->keyword == "doi") {
         node->priority = 221;
      }
      else if(node->keyword == "eprintclass") {
         node->priority = 220;
      }
      else if(node->keyword == "eprinttype") {
         node->priority = 219;
      }
      else if(node->keyword == "eprint") {
         node->priority = 218;
      }

      // ====== Additional information ======================================
      else if(node->keyword == "note") {
         node->priority = 212;
      }
      else if(node->keyword == "keywords") {
         node->priority = 211;
      }
      else if(node->keyword == "abstract") {
         node->priority = 210;
      }

      // ====== Download ====================================================
      else if(node->keyword == "url") {
         node->priority = 199;
      }
      else if(node->keyword == "urldate") {
         node->priority = 198;
      }
      else if(node->keyword == "url.size") {
         node->priority = 197;
      }
      else if(node->keyword == "url.md5") {
         node->priority = 196;
      }
      else if(node->keyword == "url.mime") {
         node->priority = 195;
      }
      else if(node->keyword == "url.pagesize") {
         node->priority = 194;
      }
      else if(node->keyword == "url.checked") {
         node->priority = 193;
      }
      else if(node->keyword == "url.keywords") {
         node->priority = 192;
      }
      else if(node->keyword == "file") {
         node->priority = 191;
      }
      else if(node->keyword == "repository") {
         node->priority = 190;
      }

      // ====== Versioning ==================================================
      else if(node->keyword == "version") {
         node->priority = 159;
      }
      else if(node->keyword == "introducedin") {
         node->priority = 158;
      }
      else if(node->keyword == "hal_id") {
         node->priority = 156;
      }
      else if(node->keyword == "hal_version") {
         node->priority = 155;
      }
      else if(node->keyword == "swhid") {
         node->priority = 150;
      }

      // ====== License =====================================================
      else if(node->keyword == "license") {
         node->priority = 100;
      }

      // ====== Other entries ===============================================
      else if(node->keyword == "crossref") {
         node->priority = 10;
      }
      else if(node->keyword == "addendum") {
         node->priority = 1;
      }

      else {
         // printf("UNKNOWN=<%s>\n", node->keyword.c_str());
      }
   }

   return node;
}
