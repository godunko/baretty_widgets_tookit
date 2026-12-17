--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Encode cell styles into ANSI escape sequences (SELECT GRAPHICS RENDITION)

package uTUI.Styles.ANSI
  with Pure, No_Elaboration_Code_All
is

   procedure Encode
     (Style   : uTUI.Styles.Cell_Style;
      Encoded : out uTUI.Code_Unit_Array;
      Last    : out Natural);

   procedure Encode
     (Active  : uTUI.Styles.Cell_Style;
      Style   : uTUI.Styles.Cell_Style;
      Encoded : out uTUI.Code_Unit_Array;
      Last    : out Natural);

end uTUI.Styles.ANSI;