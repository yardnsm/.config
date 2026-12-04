# ./zsh/.zshev
s/\(TMUX_SPOTIFY_API_KEY="\).*\("\)$/\1{{ TMUX_SPOTIFY_API_KEY }}\2/

# ./git/local
s/^\(  name = \).*$/\1{{ GIT_PRIMARY_NAME }}/
s/^\(  email = \).*$/\1{{ GIT_PRIMARY_EMAIL }}/
s/^\(  user = \).*$/\1{{ GIT_PRIMARY_USER }}/

# ./bin/setup-git-personal
s/^\(readonly NAME="\).*\("\)$/\1{{ GIT_PERSONAL_NAME }}\2/
s/^\(readonly EMAIL="\).*\("\)$/\1{{ GIT_PERSONAL_EMAIL }}\2/
s/^\(readonly GITHUB_USER="\).*\("\)$/\1{{ GIT_PERSONAL_GITHUB_USER }}\2/
