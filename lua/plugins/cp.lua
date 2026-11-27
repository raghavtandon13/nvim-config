return {
    {
        'kawre/leetcode.nvim',
        build = ':TSUpdate html',
        opts = {
            lang = 'cpp',
            picker = { provider = 'snacks-picker' },
        },
    },
}
