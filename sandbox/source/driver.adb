--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;

with Application;

procedure Driver is
begin
   Application.Initialize;

   begin
      Application.Run;

   exception
      when others =>
         Application.Finalize;

         raise;
   end;

   Application.Finalize;
end Driver;
