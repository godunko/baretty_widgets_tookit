--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Encode cell styles into ANSI escape sequences (SELECT GRAPHICS RENDITION)
--
--  The buffer is updated with the ANSI escape sequences. The `Last` parameter
--  indicates the index of the last element in the buffer in both input and
--  output.

package uTUI.Styles.ANSI
  with Pure, No_Elaboration_Code_All
is

   procedure Encode
     (Style   : uTUI.Styles.Cell_Style;
      Encoded : in out uTUI.Code_Unit_Array;
      Last    : in out Natural_32);
   --  Encode a single cell style into ANSI escape sequences. It resets the
   --  style to the default state before applying the specified cell style.

   procedure Encode
     (Active  : uTUI.Styles.Cell_Style;
      Style   : uTUI.Styles.Cell_Style;
      Encoded : in out uTUI.Code_Unit_Array;
      Last    : in out Natural_32);
   --  Encode the difference between the active and target cell styles into
   --  ANSI escape sequences.

end uTUI.Styles.ANSI;