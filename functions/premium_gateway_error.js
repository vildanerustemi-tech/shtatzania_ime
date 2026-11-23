"use strict";

/** Public gateway error independent of transport. */
class GatewayError extends Error {
  /**
   * Creates an error safe for callable responses.
   * @param {string} code Callable status.
   * @param {string} message Public description.
   */
  constructor(code, message) {
    super(message);
    this.code = code;
  }
}
module.exports = {GatewayError};
