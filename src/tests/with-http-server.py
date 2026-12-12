#!/usr/bin/env python3
# -*- coding: utf-8 -*-
# ==========================================================================
#                ____  _ _   _____   __  ______
#                | __ )(_) |_|_   _|__\ \/ / ___|___  _ ____   __
#                |  _ \| | '_ \| |/ _ \  / |   / _ \| '_ \ \ / /
#                | |_) | | |_) | |  __//  \ |__| (_) | | | \ V /
#                |____/|_|_.__/|_|\___/_/\_\____\___/|_| |_|\_/
#
#                          ---  BibTeX Converter  ---
#                   https://www.nntb.no/~dreibh/bibtexconv/
# ==========================================================================
#
# BibTeX Converter
# Copyright (C) 2010-2027 by Thomas Dreibholz
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
#
# Contact: thomas.dreibholz@gmail.com

import functools
import getopt
import http.server
import os
import socketserver
import subprocess
import sys
import threading


class LocalThreadingHTTPServer(http.server.ThreadingHTTPServer):
   def server_bind(self) -> None:
      socketserver.TCPServer.server_bind(self)
      host, port = self.server_address[:2]
      self.server_name = host.decode("utf-8") if isinstance(host, (bytes, bytearray)) else host
      self.server_port = port


class QuietHTTPRequestHandler(http.server.SimpleHTTPRequestHandler):
   extensions_map = {
      **http.server.SimpleHTTPRequestHandler.extensions_map,
      ".pdf": "application/pdf",
      ".txt": "text/plain",
      ".xml": "application/xml",
   }

   def log_message(self, format: str, *args: object) -> None:
      pass


def write_valid_pdf(path: str) -> None:
   objects = [
      b"1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n",
      b"2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n",
      b"3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] >>\nendobj\n",
   ]
   out = bytearray(b"%PDF-1.4\n")
   offsets: list[int] = []
   for obj in objects:
      offsets.append(len(out))
      out.extend(obj)
   xref_offset = len(out)
   out.extend(f"xref\n0 {len(objects) + 1}\n".encode("ascii"))
   out.extend(b"0000000000 65535 f \n")
   for off in offsets:
      out.extend(f"{off:010d} 00000 n \n".encode("ascii"))
   out.extend(
      f"trailer\n<< /Size {len(objects) + 1} /Root 1 0 R >>\nstartxref\n{xref_offset}\n%%EOF\n".encode("ascii")
   )
   parent = os.path.dirname(os.path.abspath(path))
   if parent:
      os.makedirs(parent, exist_ok=True)
   with open(path, "wb") as f_pdf:
      f_pdf.write(out)


def main() -> int:
   if "--" not in sys.argv[1:]:
      sys.stderr.write(
         "Usage: with-http-server.py [--generate-pdf=FILE] <serve_dir> <template_in> <template_out> "
         "-- <cmd1...> [:: <cmd2...>]\n"
      )
      return 1

   sep_index = sys.argv.index("--")
   pre_args = sys.argv[1:sep_index]
   raw_args = sys.argv[sep_index + 1:]

   try:
      opts, pos_args = getopt.gnu_getopt(pre_args, "", ["generate-pdf="])
   except getopt.GetoptError as err:
      sys.stderr.write(f"ERROR: {err}\n")
      return 1

   if len(pos_args) != 3:
      sys.stderr.write("ERROR: Expected <serve_dir> <template_in> <template_out> before '--'!\n")
      return 1

   for opt, val in opts:
      if opt == "--generate-pdf":
         write_valid_pdf(val)

   serve_dir = os.path.abspath(pos_args[0])
   template_in = pos_args[1]
   template_out = pos_args[2]

   commands: list[list[str]] = []
   current: list[str] = []
   for token in raw_args:
      if token == "::":
         if current:
            commands.append(current)
            current = []
      else:
         current.append(token)
   if current:
      commands.append(current)

   if not commands:
      sys.stderr.write("ERROR: No command specified after '--'!\n")
      return 1

   handler = functools.partial(QuietHTTPRequestHandler, directory=serve_dir)
   try:
      server = LocalThreadingHTTPServer(("127.0.0.1", 0), handler)
   except OSError as err:
      sys.stderr.write(f"SKIP: Cannot bind 127.0.0.1 loopback server: {err}\n")
      return 77

   port = server.server_address[1]
   base_url = f"http://127.0.0.1:{port}"

   with open(template_in, "r", encoding="utf-8") as f_in:
      content = f_in.read().replace("@HTTP_SERVER_URL@", base_url)
   with open(template_out, "w", encoding="utf-8") as f_out:
      f_out.write(content)

   thread = threading.Thread(target=server.serve_forever, daemon=True)
   thread.start()

   env = os.environ.copy()
   env["NO_PROXY"] = "127.0.0.1,localhost"
   env["no_proxy"] = "127.0.0.1,localhost"

   try:
      for cmd in commands:
         result = subprocess.run(cmd, env=env)
         if result.returncode != 0:
            return result.returncode
   finally:
      server.shutdown()
      server.server_close()

   return 0


if __name__ == "__main__":
   sys.exit(main())
