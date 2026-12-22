--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Restrictions (No_Elaboration_Code);

package uTUI.Vectors
  with Pure
is

   type Vector is record
      Rows    : Row_Displacement;
      Columns : Column_Displacement;
   end record;

end uTUI.Vectors;