return {
  {
    "sirtaj/vim-openscad",
    ft = "openscad",

    config = function()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "openscad",
        callback = function(event)
          local function save_current_file()
            local file = vim.api.nvim_buf_get_name(event.buf)

            if file == "" then
              vim.notify(
                "Save the OpenSCAD file first",
                vim.log.levels.ERROR
              )
              return nil
            end

            vim.cmd.write()
            return file
          end

          vim.api.nvim_buf_create_user_command(
            event.buf,
            "ScadPreview",
            function()
              local file = save_current_file()
              if not file then
                return
              end

              vim.system({
                "openscad",
                file,
              }, {
                detach = true,
              })

              vim.notify("Opened file in OpenSCAD")
            end,
            {
              desc = "Open current file in OpenSCAD",
            }
          )

          vim.api.nvim_buf_create_user_command(
            event.buf,
            "ScadExport",
            function()
              local file = save_current_file()
              if not file then
                return
              end

              local output =
                vim.fn.fnamemodify(file, ":r") .. ".stl"

              vim.notify("Rendering STL…")

              vim.system(
                {
                  "openscad",
                  "-o",
                  output,
                  file,
                },
                {
                  text = true,
                },
                function(result)
                  vim.schedule(function()
                    if result.code == 0 then
                      vim.notify("Exported: " .. output)
                    else
                      local error_message = result.stderr

                      if not error_message or error_message == "" then
                        error_message = "OpenSCAD export failed"
                      end

                      vim.notify(
                        error_message,
                        vim.log.levels.ERROR
                      )
                    end
                  end)
                end
              )
            end,
            {
              desc = "Export current model as STL",
            }
          )

          vim.keymap.set(
            "n",
            "<leader>op",
            "<cmd>ScadPreview<cr>",
            {
              buffer = event.buf,
              desc = "OpenSCAD: Preview",
            }
          )

          vim.keymap.set(
            "n",
            "<leader>oe",
            "<cmd>ScadExport<cr>",
            {
              buffer = event.buf,
              desc = "OpenSCAD: Export STL",
            }
          )
        end,
      })
    end,
  },
}
