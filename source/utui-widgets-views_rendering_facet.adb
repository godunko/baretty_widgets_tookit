--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

separate (uTUI.Widgets)
package body Views_Rendering_Facet is

   ----------------
   -- Invalidate --
   ----------------

   procedure Invalidate
     (Self : in out View_Renderable'Class;
      Area : uTUI.Rectangles.Rectangle)
   is
      use type uTUI.Types.Container_Access;
      use type uTUI.Types.Shell_Access;

      Damaged : uTUI.Rectangles.Rectangle := Area;
      Current : uTUI.Types.Widget_Access := Widget (Self)'Unchecked_Access;
      Parent  : uTUI.Types.Container_Access := Current.Parent;
      Shell   : uTUI.Types.Shell_Access;

   begin
      uTUI.Rectangles.Intersect
        (Damaged,
         uTUI.Rectangles.Construct
           (uTUI.Points.Point'(0, 0),
            uTUI.Implementation.Views_Geometry.Internals.Get_Extent
              (Current.all)));
      --  Clip the damage region to the initial widget's extent.

      while not uTUI.Rectangles.Is_Empty (Damaged) loop
         uTUI.Rectangles.Translate
           (Damaged,
            uTUI.Implementation.Views_Geometry.Internals.Get_Displacement
              (Current.all));
         --  Translate the damage region into coordinate system of the
         --  parent widget.

         if Parent = null then
            --  By convention, root widget have no parent, but might be
            --  associated with a shell.

            Shell :=
              uTUI.Implementation.Views_Aggregation.Internals.Get_Shell
                (Current.all);

            if Shell /= null then
               Shell.Invalidate (Damaged);
               --  Accumulate the damage region in the shell.
            end if;

            exit;
         end if;

         uTUI.Rectangles.Intersect
           (Damaged,
            uTUI.Rectangles.Construct
              (uTUI.Points.Point'(0, 0),
               uTUI.Implementation.Views_Geometry.Internals.Get_Extent
                 (Parent.all)));
         --  Clip the damage region to the parent's extent.

         Current := uTUI.Types.Widget_Access (Parent);
         Parent  := Current.Parent;
      end loop;
   end Invalidate;

end Views_Rendering_Facet;