local map = vim.keymap.set

map('n', '<leader>rr', function()
    local cwd = '/home/raghav/Code/crap/audio'
    vim.notify('audio: building...')
    vim.system(
        { 'cargo', 'build' },
        { cwd = cwd, text = true },
        vim.schedule_wrap(function(out)
            if out.code ~= 0 then
                vim.notify('audio: build failed\n' .. (out.stderr or ''), vim.log.levels.ERROR)
                return
            end
            vim.system(
                { 'sh', '-c', 'pkill -x audio; exec cargo run >/tmp/audio.log 2>&1 </dev/null' },
                { cwd = cwd, detach = true }
            )
            vim.notify('audio: started')
        end)
    )
end, { desc = 'Restart audio (cargo run)' })
