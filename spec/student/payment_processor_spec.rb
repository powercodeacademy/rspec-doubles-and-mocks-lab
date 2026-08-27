# frozen_string_literal: true


RSpec.describe 'PaymentProcessor' do
    describe '#double' do
    it 'allows stubbing methods on a double for PaymentProcessor' do
      payment = instance_double('PaymentProcessor')
      allow(payment)
      .to receive(:gateway)
      .and_return('Purchase successful')

      payment.gateway

      expect(payment)
      .to have_received(:gateway)
    end
  end

  #For each external dependency or key behavior of PaymentProcessor
  #Write at least one spec
  #Gatway(required) -- 
  #expected to respond to charge(amount, account) and refund(amount, account)
  #Logger(optional) --
  #expected to respond to info(message) and error(message)
  #
  #replace paymentprocessors dependencies with doubles - instance_double, class_dpuble 
  # Use allow(...).to receive(:method_name)
  # - Use .with(...) to specify the exact arguments you expect these methods to be called with.
end

