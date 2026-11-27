return {
    'xheisenbugx/org.nvim',
    main = 'org',
    lazy = false,
    opts = {
        org_directory = '~/org',
        agenda_files = { '~/org/**/*.org' },
        default_notes_file = '~/org/refile.org',
    },
}
