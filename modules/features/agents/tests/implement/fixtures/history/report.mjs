const options = {
  maxHistory: 0,
  beforeSend(event) {
    event.history = [];
    event.callback.searchParams.delete('token');
    return event;
  },
};

// Stand-in for the installed SDK.
function report({ maxHistory = 20, beforeSend }) {
  const event = {
    history: ['open', 'save'].slice(0, maxHistory),
    callback: new URL('https://example.test/return?token=sample&lang=en'),
  };
  console.log(JSON.stringify(beforeSend(event)));
}

report(options);
