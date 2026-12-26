function dbee_conn -d "Build DBEE_CONNECTIONS for nvim-dbee from .env files, one connection per file"
    # Usage: dbee_conn path/to/a.env path/to/b.env ...
    #
    # Each file holds one connection:
    #   DATABASE_CONNECTION_NAME   (required)
    #   DATABASE_URL               (required), e.g. postgres://user:pass@localhost:5432/db?sslmode=disable
    #   DATABASE_DRIVER            (optional, dbee type, defaults to postgres)
    #
    # The files are parsed, not sourced: nothing in them runs and they don't leak into the shell.

    if test (count $argv) -eq 0
        echo "Usage: dbee_conn FILE.env [FILE.env ...]" >&2
        return 1
    end

    set -l conns
    set -l failed 0

    for file in $argv
        if not test -r $file
            echo "dbee_conn: cannot read $file, skipped" >&2
            set failed 1
            continue
        end

        set -l name
        set -l url
        set -l driver

        while read -l line
            # KEY=VALUE, optionally prefixed by "export", optionally quoted
            set -l kv (string match -r '^\s*(?:export\s+)?(DATABASE_\w+)\s*=\s*["\']?(.*?)["\']?\s*$' -- $line)
            or continue
            switch $kv[2]
                case DATABASE_CONNECTION_NAME
                    set name $kv[3]
                case DATABASE_URL
                    set url $kv[3]
                case DATABASE_DRIVER
                    set driver $kv[3]
            end
        end <$file

        if test -z "$name" -o -z "$url"
            echo "dbee_conn: $file needs DATABASE_CONNECTION_NAME and DATABASE_URL, skipped" >&2
            set failed 1
            continue
        end

        # Laravel-style names to dbee's
        switch (string lower -- "$driver")
            case '' pgsql postgresql
                set driver postgres
        end

        set -a conns (jq -nc --arg name $name --arg url $url --arg type $driver '{name: $name, url: $url, type: $type}')
        echo "✓ $name ($driver)"
    end

    if test (count $conns) -eq 0
        echo "dbee_conn: no connection built, DBEE_CONNECTIONS left unchanged" >&2
        return 1
    end

    set -gx DBEE_CONNECTIONS (printf '%s\n' $conns | jq -sc .)
    echo "DBEE_CONNECTIONS exported with "(count $conns)" connection(s)"
    return $failed
end
