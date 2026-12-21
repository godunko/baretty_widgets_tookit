--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with Interfaces.C_Streams;

package body uTUI.Terminal.Output is

   ------------
   -- Output --
   ------------

   procedure Output (B : Code_Unit) is
      Result : Interfaces.C_Streams.int with Unreferenced;

   begin
      Result :=
        Interfaces.C_Streams.fputc
          (Interfaces.C_Streams.int (B), Interfaces.C_Streams.stdout);
      Result := Interfaces.C_Streams.fflush (Interfaces.C_Streams.stdout);
   end Output;

   ------------
   -- Output --
   ------------

   procedure Output (B : Code_Unit_Array) is
      Result : Interfaces.C_Streams.int with Unreferenced;

   begin
      for J in B'Range loop
         Result :=
           Interfaces.C_Streams.fputc
             (Interfaces.C_Streams.int (B (J)), Interfaces.C_Streams.stdout);
      end loop;

      Result := Interfaces.C_Streams.fflush (Interfaces.C_Streams.stdout);
   end Output;

end uTUI.Terminal.Output;
