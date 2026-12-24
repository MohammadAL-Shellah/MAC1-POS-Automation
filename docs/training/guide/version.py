"""The only place for the version of the guide. Add one line to CHANGES for every new version (newest first)."""
VERSION = '3.3'
DATE = '24 December 2026'
SCREENS = 'MAC1 versions 1.2.498 to 1.2.610. Portal version 2026.12.23.5.'
# (version, date, what changed, chapters)
CHANGES = [
    ('3.3', '24 December 2026', 'Links to open the Master Portal and the Portal in QA', '1'),
    ('3.2', '24 December 2026', 'The person to ask for the Master Portal', '16, 19'),
    ('3.1', '24 December 2026', 'Company logo, and the people to ask for each application', '16, 19'),
    ('3', '24 December 2026', 'Practical exercises with a sign-off page, one page for every day, names of all reports, more solutions for problems, Arabic version', '12, 16, 17, 18, 19'),
    ('2', '24 December 2026', 'New order from the company to Close Day, all inventory screens, colours and pictures', 'All'),
    ('1', '24 December 2026', 'First version', 'All')]
# Who to ask: (application, names). Shown in chapters 16 and 19
CONTACTS = [('MAC1 (POS)', 'Alaa Ashour, Haitham Tarakhan, Saif Aladwan'), ('Portal and reports', 'Mohammad Zaini'), ('Master Portal', 'Saleh Al Shanteer')]
# Links of the QA environment: (application, address). Shown in chapter 1. Never write a user name or password here
LINKS = [('Master Portal', 'https://qa.minerets.com/ShopMaster'), ('Portal of the QA company', 'https://qa.minerets.com/env/MacOne_255b989cce714d828b70d1f9e4367412/')]
