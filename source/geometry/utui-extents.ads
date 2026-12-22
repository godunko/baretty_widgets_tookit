--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Vector of non-negative sizes for rows and columns.
--
--  Represents the extent of a rectangular area in terms of rows and columns.

pragma Restrictions (No_Elaboration_Code);

package uTUI.Extents
  with Pure
is

   type Extent is record
      Rows    : Row_Extent;
      Columns : Column_Extent;
   end record;

   function Is_Empty (Self : Extent) return Boolean;

private

   function Is_Empty (Self : Extent) return Boolean
   is (Self.Rows = 0 or Self.Columns = 0);

end uTUI.Extents;