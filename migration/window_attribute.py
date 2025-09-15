import datetime


class WindowAttribute:
    START = False
    END = True

    def __init__(self, dt_ref, is_window_end):
        self.is_window_end = is_window_end
        self.__update(dt_ref)

    def __update(self, dt):
        self.dt_ref = dt
        self.time_dash = dt.strftime('%Y-%m-%d %H:%M:%S')
        self.time_no_dash = dt.strftime('%Y%m%dT%H%M%S')
        self.date_dash = dt.strftime('%Y-%m-%d')
        self.date_no_dash = dt.strftime('%Y%m%d')
        self.date = dt.date()
