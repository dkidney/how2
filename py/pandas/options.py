import pandas as pd

# https://pandas.pydata.org/docs/user_guide/options.html#options-available

# set_option
pd.set_option('display.max_rows', 1000)
pd.set_option('display.max_columns', 1000)
pd.set_option('display.max_colwidth', 1000)
pd.set_option('display.width', 1000)
pd.set_option('display.float_format', '{:2f}'.format)
pd.set_option('display.notebook_repr_html', False)

# describe_option
pd.describe_option() # describe all registered options
pd.describe_option('display.max_columns') # describe listed option(s)

# get_option
pd.get_option('display.max_columns')

# reset_option
pd.reset_option('display.max_columns') # resets to default value

# option_context
with pd.option_context(
    'display.max_rows', 1000,
    'display.max_columns', 1000,
    'display.max_colwidth', 1000,
    'display.width', 1000,
    'display.float_format', '{:2f}'.format
):
    print(df)
