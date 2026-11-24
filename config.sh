# Android Auto Day/Night config
ENABLED=1          # 0 = leave Android Auto's day/night setting alone
FORCE=""           # "" = follow sunrise/sunset; or day / night / car to pin a value
MAX_SLEEP=300      # longest single sleep (s). Shell sleep pauses during deep sleep, so the
                   # wall clock is re-checked this often; each wake is just date + awk.
PENDING_RETRY=120  # while a change waits for Android Auto to disconnect, re-check this often (s)
TASK_CLEANUP=1     # close AA settings left in the background so connecting doesn't pop it up
VERBOSE_AA_LOGS=0  # 1 = enable verbose Android Auto day/night log tags (debugging)
