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
# Copyright (C) 2010-2026 by Thomas Dreibholz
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
import http.server
import os
import subprocess
import sys
import threading


class QuietHTTPRequestHandler(http.server.SimpleHTTPRequestHandler):
   extensions_map = {
      **http.server.SimpleHTTPRequestHandler.extensions_map,
      ".pdf": "application/pdf",
      ".txt": "text/plain",
      ".xml": "application/xml",
   }

   def log_message(self, format: str, *args: object) -> None:
      pass


def main() -> int:
   if "--" not in sys.argv[1:]:
      sys.stderr.write(
         "Usage: with-http-server.py <serve_dir> <template_in> <template_out> -- <cmd1...> [:: <cmd2...>]\n"
      )
      return 1

   sep_index = sys.argv.index("--")
   if sep_index != 4:
      sys.stderr.write("ERROR: Expected <serve_dir> <template_in> <template_out> before '--'!\n")
      return 1

   serve_dir = os.path.abspath(sys.argv[1])
   template_in = sys.argv[2]
   template_out = sys.argv[3]
   raw_args = sys.argv[sep_index + 1:]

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
      server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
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
