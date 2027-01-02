--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

separate (uTUI.Widgets)
package body Views_Geometry_Facet is

   ------------
   -- Extent --
   ------------

   function Extent (Self : View_Geometry'Class) return uTUI.Extents.Extent is
   begin
      return (Self.Height, Self.Width);
   end Extent;

   ----------------------
   -- Get_Displacement --
   ----------------------

   function Get_Displacement
     (View : View_Geometry'Class) return uTUI.Vectors.Vector is
   begin
      return
        (uTUI.Row_Displacement (View.Bounds.Top),
         uTUI.Column_Displacement (View.Bounds.Left));
   end Get_Displacement;

   ------------
   -- Height --
   ------------

   function Height (Self : View_Geometry'Class) return uTUI.Row_Extent is
   begin
      return Self.Bounds.Bottom - Self.Bounds.Top;
   end Height;

   ---------------
   -- Internals --
   ---------------

   package body Internals is

      ----------------
      -- Get_Bounds --
      ----------------

      function Get_Bounds
        (View : View_Geometry'Class) return uTUI.Rectangles.Rectangle
      is (View.Bounds);

      function Get_Displacement
        (View : View_Geometry'Class) return uTUI.Vectors.Vector
      renames Views_Geometry_Facet.Get_Displacement;

      procedure Set_Bounds
        (View   : in out View_Geometry'Class;
         Bounds : uTUI.Rectangles.Rectangle)
      renames Views_Geometry_Facet.Set_Bounds;

   --  function Get_Bounds
   --    (View : View_Geometry'Class) return uTUI.Rectangles.Rectangle;

   --  ----------------
   --  -- Get_Bounds --
   --  ----------------

   --  function Get_Bounds
   --    (View : View_Geometry'Class) return uTUI.Rectangles.Rectangle is
   --  begin
   --     return View.Bounds;
   --  end Get_Bounds;

   end Internals;

   ----------------
   -- Set_Bounds --
   ----------------

   procedure Set_Bounds
     (View   : in out View_Geometry'Class;
      Bounds : uTUI.Rectangles.Rectangle)
   is
      use type uTUI.Rectangles.Rectangle;

   begin
      if View.Bounds /= Bounds then
         View.Bounds := Bounds;

         View.On_Bounds_Changed;
      end if;
   end Set_Bounds;

   -----------
   -- Width --
   -----------

   function Width (Self : View_Geometry'Class) return uTUI.Column_Extent is
   begin
      return Self.Bounds.Right - Self.Bounds.Left;
   end Width;

end Views_Geometry_Facet;