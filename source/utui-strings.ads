--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Utilities to represent strings

package uTUI.Strings
  with Pure, No_Elaboration_Code_All
is

   type String_Literal_View is private
   with
     String_Literal => As_String_Literal_View,
     Iterable       =>
       (First       => First,
        Next        => Next,
        Has_Element => Has_Element,
        Element     => Element);
   --  Encapsulates a view of a string literal without owning it. Useful for
   --  efficiently passing string literals stored in FLASH around.

   type Cursor is private;

   function As_String_Literal_View
     (Literal : Wide_Wide_String) return String_Literal_View;

   function First (Self : String_Literal_View) return Cursor;

   function Next
     (Self     : String_Literal_View;
      Position : Cursor) return Cursor;

   function Has_Element
     (Self     : String_Literal_View;
      Position : Cursor) return Boolean;

   function Element
     (Self     : String_Literal_View;
      Position : Cursor) return Code_Point;

private

   type Wide_Wide_String_Access is access constant Wide_Wide_String
   with Storage_Size => 0;

   type String_Literal_View is record
      Data : Wide_Wide_String_Access;
   end record;

   type Cursor is record
      Index : Natural := 0;
   end record;

end uTUI.Strings;